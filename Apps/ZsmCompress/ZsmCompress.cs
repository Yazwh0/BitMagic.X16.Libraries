// Needed for calling from BMASM
using System;
using System.Collections;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.Design;
using System.Diagnostics;
using System.Diagnostics.Metrics;
using System.IO;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Security;
using System.Security.Cryptography;
using System.Text;

namespace ZsmCompress;

public static class ZsmCompressor
{
    public static byte[] Compress(byte[] inputData, int bank, int address, out int dictionarySize, out int dataSize, out int pcmSize, out string procs)
    {
        var parser = new ZsmParser(1, false);
        // ParseStream now returns PCM instruments and raw PCM bytes; preserve previous behavior by ignoring instruments but pass them to CreatZsmComp.
        var (_, parsedBlocks, parsedPcmContainer, parsedPcmData) = parser.ParseStream(new MemoryStream(inputData));
        var blocks = parsedBlocks ?? new List<ZsmBlock>();

        var hashCounts = new Dictionary<string, (int Count, int Index, int Address)>();
        var hashSize = 0;
        var zsmBlocks = new List<int>();

        address = (bank << 16) + (address & 0xffff); // 0x02a000;

        address = AddAddress(address, blocks.Count * 3); // move the address on away from the pointers

        foreach (var i in blocks)
        {
            if (hashCounts.ContainsKey(i.DataHashHex))
            {
                var hashCount = hashCounts[i.DataHashHex];
                zsmBlocks.Add(hashCount.Address);

                hashCount.Count++;
                hashCounts[i.DataHashHex] = hashCount;
            }
            else
            {
                i.Address = address;
                zsmBlocks.Add(address);

                hashCounts[i.DataHashHex] = (1, hashCounts.Count, address);
                hashSize += i.Data.Length;

                address = AddAddress(address, i.Length);
            }
        }

        dictionarySize = blocks.Count * 3;
        dataSize = hashSize;

        // 'address' now points to the banked address immediately after the unique block data.
        // Pass parsed instruments + pcm blob + the start address so CreatZsmComp can append each instrument padded to 16 bytes
        // and set its Address field to the correct banked address.
        return CreatZsmComp(zsmBlocks, hashCounts, blocks, parsedPcmContainer, parsedPcmData, address, out pcmSize, out procs);
    }

    private static int AddAddress(int address, int length)
    {
        var bank = (address & 0xFF0000) >> 16;
        var rawAddress = address & 0x00FFFF;

        if (rawAddress < 0xa000)
            throw new Exception();

        rawAddress -= 0xa000;
        rawAddress += length;

        // the first byte after a bank is $a000 in the next one, not $c000
        while (rawAddress >= 0x2000)
        {
            rawAddress -= 0x2000;
            bank++;
        }

        rawAddress += 0xa000;

        return (bank << 16) | rawAddress;
    }

    // Writes the pointer table followed by the unique blocks in dictionary order.
    // - Each entry in `zsmBlocks` is written as 3 bytes little-endian (low, mid, high).
    // - Unique blocks are written in ascending Index order from `hashCounts`.
    // - If `pcmContainer` is provided, each instrument's PCM data is appended after the block data.
    //   Each instrument is individually padded so it starts on a 16-byte boundary. The instrument's
    //   `Address` property is set to the banked address where its sample data begins.
    // - If no `pcmContainer` but `pcmData` is present, the entire blob is appended and aligned to 16 bytes.
    // Returns the generated output and sets out `pcmSize` to the total size of appended PCM data including padding.
    private static byte[] CreatZsmComp(
        List<int> zsmBlocks,
        Dictionary<string, (int Count, int Index, int Address)> hashCounts,
        List<ZsmBlock> blocks,
        PcmContainer? pcmContainer,
        byte[]? pcmData,
        int pcmStartAddress,
        out int pcmSize,
        out string procs)
    {
        if (zsmBlocks is null) throw new ArgumentNullException(nameof(zsmBlocks));
        if (hashCounts is null) throw new ArgumentNullException(nameof(hashCounts));
        if (blocks is null) throw new ArgumentNullException(nameof(blocks));

        using var outputStream = new MemoryStream();
        pcmSize = 0;
        procs = "";

        // Write pointer table: each pointer as 3 bytes little-endian
        foreach (var ptr in zsmBlocks)
        {
            var value = ptr - 1;
            outputStream.WriteByte((byte)(value & 0xFF));
            outputStream.WriteByte((byte)((value >> 8) & 0xFF));
            outputStream.WriteByte((byte)((value >> 16) & 0xFF));
        }

        // Write unique blocks in order of their Index value (ascending)
        foreach (var kv in hashCounts.OrderBy(kv => kv.Value.Index))
        {
            var address = kv.Value.Address;

            // Prefer finding block by Address (unique blocks had Address assigned).
            var block = blocks.First(b => b.Address == address);

            outputStream.Write(block.Data, 0, block.Data.Length);
        }

        // If we have a PCM container with per-instrument data, append each instrument padded to 16 bytes
        if (pcmContainer is not null && pcmContainer.Instruments is { Count: > 0 })
        {
            // Start with the banked address that corresponds to the current output position
            int currBankedAddress = pcmStartAddress;

            var sb = new StringBuilder();

            // Ensure instruments are appended in index order for deterministic layout
            foreach (var inst in pcmContainer.Instruments.OrderBy(i => i.Index))
            {
                // Pad output to 16-byte boundary before this instrument
                long mod = outputStream.Length % 16;
                int pad = (int)((16 - mod) % 16);
                if (pad > 0)
                {
                    var padBytes = new byte[pad];
                    outputStream.Write(padBytes, 0, pad);
                    pcmSize += pad;
                    currBankedAddress = AddAddress(currBankedAddress, pad);
                }

                // Record instrument address (banked)
                inst.Address = currBankedAddress;
                inst.LoopAddress = AddAddress(currBankedAddress, inst.LoopPoint);

                // Append instrument data
                if (inst.Data is not null && inst.Data.Length > 0)
                {
                    outputStream.Write(inst.Data, 0, inst.Data.Length);
                    pcmSize += inst.Data.Length;
                    currBankedAddress = AddAddress(currBankedAddress, inst.Data.Length);
                }

                sb.AppendLine(inst.GetSproc());
            }

            sb.AppendLine(".pcmrates_rate:");
            foreach (var i in pcmContainer.PcmVariableRates.Values)
            {
                sb.AppendLine($"    .byte ${i.Rate:X2}");
            }
            sb.AppendLine(".pcmrates_framecounter:");
            foreach (var i in pcmContainer.PcmVariableRates.Values)
            {
                sb.AppendLine($"    .byte ${i.FrameCount:X2}");
            }
            sb.AppendLine(".instruments_table:");
            sb.AppendLine("    .word pcm_no_instrument");
            foreach (var inst in pcmContainer.Instruments.OrderBy(i => i.Index))
            {
                sb.AppendLine($"    .word play_instrument_{inst.Index}");
            }

            sb.AppendLine(".instruments_loop_table:");
            sb.AppendLine("    .word tick:pcm_all_done");
            foreach (var inst in pcmContainer.Instruments.OrderBy(i => i.Index))
            {
                if (inst.IsLooped)
                    sb.AppendLine($"    .word loop_instrument_{inst.Index}");
                else
                    sb.AppendLine($"    .word tick:pcm_no_loop");
            }

            procs = sb.ToString();
        }
        else if (pcmData is not null && pcmData.Length > 0)
        {
            // Fallback: append the whole blob aligned to 16 bytes
            long mod = outputStream.Length % 16;
            int pad = (int)((16 - mod) % 16);
            if (pad > 0)
            {
                var padBytes = new byte[pad];
                outputStream.Write(padBytes, 0, pad);
                pcmSize += pad;
            }

            outputStream.Write(pcmData, 0, pcmData.Length);
            pcmSize += pcmData.Length;
        }
        else
        {
            // no PCM appended; pcmSize remains 0
        }


        return outputStream.ToArray();
    }
}

internal sealed record ZsmHeader(
    byte Version,
    int LoopPoint,       // 24-bit little-endian
    int PcmOffset,       // 24-bit little-endian (0 = no PCM)
    byte FmChannelMask,
    ushort PsgChannelMask,
    ushort TickRate
);

internal sealed record PcmInstrumentEvent
(
    byte Rate,
    byte AudioCtrl,
    bool InstrumentEvent
);

internal sealed record PcmVariableRate
(
    byte Rate,
    byte FrameCount
);

[DebuggerDisplay("Length={Length} Hash={DataHashHex,nq}")]
internal sealed record ZsmBlock(
    long Offset,     // file offset where block starts (relative to file start)
    int Length,      // length in bytes
    byte[] Data,     // raw bytes of the music stream for this block (includes trailing pause/end marker)
    bool EndsWithPause,
    int PauseTicks   // 0 if not a Delay pause; >0 if block ends with a Delay tick count; -1 if ended with EOF (0x80)
)
{
    // SHA-256 hash of `Data`. Computed lazily and cached on first access.
    private byte[]? _dataHash;
    public byte[] DataHash => _dataHash ??= ComputeSha256Hash(Data);
    public string DataHashHex => DataHash.Length == 0 ? string.Empty : BitConverter.ToString(DataHash).Replace("-", "").ToLowerInvariant();

    public int Address { get; set; } = 0;

    private static byte[] ComputeSha256Hash(byte[]? data)
    {
        if (data is null || data.Length == 0) return Array.Empty<byte>();
        using var sha = System.Security.Cryptography.SHA256.Create();
        return sha.ComputeHash(data);
    }
}

/// <summary>
/// PCM instrument description parsed from the PCM header.
/// </summary>
internal sealed record PcmInstrument(
    byte Index,
    bool Is16Bit,
    bool IsStereo,
    int Offset,     // offset into PCM data blob (relative to PCM sample data start)
    int Length,     // length in bytes
    bool IsLooped,
    int LoopPoint,  // offset into this instrument's sample (relative)
    bool IsMultiRate,
    byte[] Data     // the actual PCM bytes for this instrument
)
{
    // Filled by CreatZsmComp when the PCM blob is appended.
    public int Address { get; set; } = 0;
    public int LoopAddress { get; set; } = 0;
    public int TotalBlockCounter => ((Length >> 4) & 0x0ff) == 0 ? (Length >> 4) : (Length >> 4) + 0x0100; // needs to be fixed for dec\dec instructions
    public int LoopBlockCounter => (((Length - LoopPoint) >> 4) & 0x0ff) == 0 ? ((Length - LoopPoint) >> 4) : ((Length - LoopPoint) >> 4) + 0x0100; // needs to be fixed for dec\dec instructions
    public byte Rate { get; set; } = 0;
    public byte BlockPerFrame { get; set; } = 0;

    public string GetSproc()
    {
        return @$"
.proc play_instrument_{Index}

    stx tick:loop_instrument_index

    ; 16byte block count
    {(SetOrStz((byte)(TotalBlockCounter & 0xff), "pcm_block_counter"))}
    {(SetOrStz((byte)((TotalBlockCounter & 0xff00) >> 8), "pcm_block_counter + 1"))}
    {(IsMultiRate ? @"
    jsr get_byte
    ; look up .A in the rate lookup
    tax
    lda pcmrates_rate, x
    sta AUDIO_RATE
    lda pcmrates_framecounter, x
    sta tick:pcm_counter
" : @$"
    {(SetOrStz(Rate, "AUDIO_RATE"))}
    {(SetOrStz(BlockPerFrame, "tick:pcm_counter"))}
    ")}
    lda #${(byte)(Address & 0xf0):X2} ; sample start l
    ldx #${(byte)((Address >> 8) & 0xff):X2} ; sample start m
    ldy #${(byte)((Address >> 16) & 0xff):X2} ; sample start h

    jmp tick:pcm_sample_return

.endproc
{(IsLooped ? $@"
.proc loop_instrument_{Index}

    {(SetOrStz((byte)(LoopBlockCounter & 0xff), "pcm_block_counter"))}
    {(SetOrStz((byte)((LoopBlockCounter & 0xff00) >> 8), "pcm_block_counter + 1"))}

    {(SetOrStz((byte)(LoopAddress & 0xf0), "pcm_sample_pointer"))}
    {(SetOrStz((byte)((LoopAddress >> 8) & 0xff), "pcm_sample_pointer + 1"))}
    {(SetOrStz((byte)((LoopAddress >> 16) & 0xff), "tick:pcm_sample_bank"))}
    {(SetOrStz((byte)((LoopAddress >> 16) & 0xff), "RAM_BANK"))} ; for the rest of this frame's blocks

    tax

    jmp tick:pcm_not_done

.endproc" : "")}
";
    }

    private string SetOrStz(byte value, string destination) => value == 0 ? $"stz {destination}" : $"ldy #${value:X2}\n    sty {destination}";
}

internal sealed record PcmContainer(
    byte LastIndex,
    List<PcmInstrument> Instruments
)
{
    public Dictionary<int, PcmVariableRate> PcmVariableRates { get; set; } = new();
};

/// <summary>
/// Parses a ZSM file and splits the music stream into blocks that end in a "pause".
/// A "pause" here is a Delay command (0x81-0xFF) whose ticks >= minPauseTicks, or EOF (0x80).
/// The parser consumes the ZSM header and the music stream up to the 0x80 marker. PCM header/data after 0x80
/// are parsed according to the Furnace / X16 ZSM spec: instruments are returned as structured objects and the PCM
/// sample data blob is returned as raw bytes as well.
///
/// New: The parser can optionally exclude EXTCMD blocks (0x40 and following bytes) from the returned block data
/// by setting includeExtCmds = false. The parser will still consume those bytes from the stream (advancing offsets),
/// but they will not be written into the block byte arrays.
/// </summary>
internal sealed class ZsmParser
{
    private readonly int _minPauseTicks;
    private readonly bool _includeExtCmds;

    /// <summary>
    /// Create a parser.
    /// minPauseTicks: a Delay command with ticks >= this value is considered a pause (block boundary). Default = 1.
    /// includeExtCmds: if false, EXTCMD blocks (0x40 + ext header + ext bytes) are consumed but not included in block data. Default = true.
    /// </summary>
    public ZsmParser(int minPauseTicks = 1, bool includeExtCmds = true)
    {
        if (minPauseTicks < 1) throw new ArgumentOutOfRangeException(nameof(minPauseTicks));
        _minPauseTicks = minPauseTicks;
        _includeExtCmds = includeExtCmds;
    }

    public (ZsmHeader Header, List<ZsmBlock> Blocks, PcmContainer? Instruments, byte[]? PcmData) ParseFile(string filePath)
    {
        using var fs = new FileStream(filePath, FileMode.Open, FileAccess.Read, FileShare.Read);
        return ParseStream(fs);
    }

    public (ZsmHeader Header, List<ZsmBlock> Blocks, PcmContainer? Instruments, byte[]? PcmData) ParseStream(Stream stream)
    {
        if (stream is null) throw new ArgumentNullException(nameof(stream));
        if (!stream.CanRead) throw new ArgumentException("Stream must be readable", nameof(stream));

        // track absolute read offset manually (works for non-seekable streams)
        long absOffset = 0;
        byte[] tmp = new byte[16];
        ReadExactly(stream, tmp, 0, 16, ref absOffset);

        // Validate header magic "zm" (0x7A 0x6D)
        if (tmp[0] != 0x7A || tmp[1] != 0x6D) throw new InvalidDataException("Not a ZSM file (missing 'zm' magic)");

        byte version = tmp[2];
        int loopPoint = ReadLe24(tmp, 3);
        int pcmOffset = ReadLe24(tmp, 6);
        byte fmMask = tmp[9];
        ushort psgMask = (ushort)(tmp[0x0A] | (tmp[0x0B] << 8));
        ushort tickRate = (ushort)(tmp[0x0C] | (tmp[0x0D] << 8));
        // reserved bytes at 0x0E-0x0F ignored

        var header = new ZsmHeader(version, loopPoint, pcmOffset, fmMask, psgMask, tickRate);

        // Pre-parse PCM section (if present) before music parsing so instrument definitions are available.
        PcmContainer? pcmContainer = null;
        byte[]? pcmData = null;

        if (header.PcmOffset != 0)
        {
            // If the input stream is not seekable, copy remaining bytes into a MemoryStream so we can seek.
            if (!stream.CanSeek)
            {
                var rest = new MemoryStream();
                stream.CopyTo(rest);
                var all = new byte[16 + rest.Length];
                Array.Copy(tmp, 0, all, 0, 16);
                Array.Copy(rest.ToArray(), 0, all, 16, (int)rest.Length);
                stream = new MemoryStream(all);
                absOffset = 16;
            }

            // At this point stream is seekable. Parse PCM header/data from header.PcmOffset, then restore position.
            long savedPos = stream.Position;
            long savedAbs = absOffset;

            long pcmHeaderAbs = header.PcmOffset;
            if (!(pcmHeaderAbs < 0 || pcmHeaderAbs > stream.Length))
            {
                stream.Position = pcmHeaderAbs;
                absOffset = pcmHeaderAbs;

                // Read 4 bytes for PCM header signature + last index
                var phdr = new byte[4];
                bool headerRead = false;
                try
                {
                    ReadExactly(stream, phdr, 0, 4, ref absOffset);
                    headerRead = true;
                }
                catch (EndOfStreamException)
                {
                    // no PCM header present
                    pcmData = null;
                    headerRead = false;
                }

                if (headerRead)
                {
                    if (phdr[0] == (byte)'P' && phdr[1] == (byte)'C' && phdr[2] == (byte)'M')
                    {
                        byte lastIndex = phdr[3];
                        int instrumentCount = lastIndex + 1;
                        int pcmHeaderSize = 4 + (16 * instrumentCount);

                        // we already read 4 bytes; read the remainder of the header
                        var fullHeader = new byte[pcmHeaderSize];
                        Array.Copy(phdr, 0, fullHeader, 0, 4);
                        if (pcmHeaderSize > 4)
                        {
                            ReadExactly(stream, fullHeader, 4, pcmHeaderSize - 4, ref absOffset);
                        }

                        // Read the remaining bytes as PCM sample blob
                        using var pcmStream = new MemoryStream();
                        var buf = new byte[4096];
                        int r;
                        while ((r = stream.Read(buf, 0, buf.Length)) > 0)
                        {
                            pcmStream.Write(buf, 0, r);
                            absOffset += r;
                        }

                        pcmData = pcmStream.Length == 0 ? Array.Empty<byte>() : pcmStream.ToArray();

                        // Parse instrument entries (initially set IsMultiRate = false; we'll update after music parse)
                        var instruments = new List<PcmInstrument>(instrumentCount);
                        for (int i = 0; i < instrumentCount; i++)
                        {
                            int baseOff = 4 + (i * 16);
                            byte instIndex = (byte)(fullHeader[baseOff + 0] + 1);
                            byte audioCtrl = fullHeader[baseOff + 1];
                            int off24 = ReadLe24(fullHeader, baseOff + 2);   // offset into pcm data blob
                            int len24 = ReadLe24(fullHeader, baseOff + 5);   // length
                            byte features = fullHeader[baseOff + 8];
                            int loopPt = ReadLe24(fullHeader, baseOff + 9);

                            bool is16 = (audioCtrl & 0x20) != 0;
                            bool isStereo = (audioCtrl & 0x10) != 0;
                            bool isLooped = (features & 0x80) != 0;

                            // Validate bounds of offset/length inside pcmData
                            if (off24 < 0 || len24 < 0 || off24 + len24 > (pcmData?.Length ?? 0))
                            {
                                // Invalid instrument spec — throw to indicate malformed PCM header.
                                throw new InvalidDataException($"PCM instrument {instIndex} references out-of-range sample data (offset {off24}, length {len24}, pcm blob length {(pcmData?.Length ?? 0)}).");
                            }

                            var instData = new byte[len24];
                            if (len24 > 0)
                                Array.Copy(pcmData!, off24, instData, 0, len24);

                            // Initially set IsMultiRate = false; we'll compute this after parsing the music stream (we need instrument playback events).
                            instruments.Add(new PcmInstrument(
                                instIndex,
                                is16,
                                isStereo,
                                off24,
                                len24,
                                isLooped,
                                loopPt,
                                false,
                                instData
                            ));
                        }

                        pcmContainer = new PcmContainer(lastIndex, instruments);
                    }
                    else
                    {
                        // Not a valid PCM header; treat as raw remaining data
                        using var remaining = new MemoryStream();
                        // include the 4 bytes already read
                        remaining.Write(phdr, 0, 4);
                        var buf2 = new byte[4096];
                        int r2;
                        while ((r2 = stream.Read(buf2, 0, buf2.Length)) > 0)
                        {
                            remaining.Write(buf2, 0, r2);
                            absOffset += r2;
                        }
                        pcmData = remaining.Length == 0 ? null : remaining.ToArray();
                    }
                }
            }

            // restore stream position to where music parsing should continue (immediately after header)
            stream.Position = savedPos;
            absOffset = savedAbs;
        }

        using var current = new MemoryStream();

        // two-pass parsing helpers and orchestration
        var playbackTicks = new List<int>();
        for (var i = 0; i <= 128; i++)
        {
            if (i == 0)
            {
                playbackTicks.Add(0);
                continue;
            }

            // 16 byte blocks per frame, at VERA's frame rate of 25MHz / (800 * 525) = 59.52Hz.
            // Rounded up, as running slightly over is absorbed by the fifo, but running under leaves gaps.
            playbackTicks.Add((int)Math.Ceiling(((25000000.0 / 512.0) * (i / 128.0)) / (25000000.0 / (800 * 525)) / 16));
        }

        // Read music bytes into memory (up to and including 0x80). Use pcm offset when available to read in one operation.
        long musicStartAbs = absOffset;
        var musicBytes = ReadMusicBytes(stream, ref absOffset, header.PcmOffset);

        // First pass: collect EXTCMD-related PCM events
        var pcmInstrumentEvents = AnalyzePcmInstrumentEvents(musicBytes);

        // Update container to set IsMultiRate flags
        pcmContainer = UpdateInstrumentMultiRate(pcmContainer, pcmInstrumentEvents);

        // Build pcmVariableRate table now that IsMultiRate is known
        if (pcmContainer is not null)
            pcmContainer.PcmVariableRates = BuildPcmVariableRateTable(pcmContainer, pcmInstrumentEvents, playbackTicks);

        // Second pass: construct blocks using populated pcmVariableRate
        var parsedBlocks = BuildBlocksFromMusicBytes(musicBytes, musicStartAbs, pcmContainer, playbackTicks);

        return (header, parsedBlocks, pcmContainer, pcmData);
    }

    // Read music bytes into a list until EOF marker (0x80) is read.
    // If pcmHeaderAbs > 0 and stream is seekable and pcmHeaderAbs lies after current absOffset,
    // read the entire music region in one ReadExactly operation to preserve offsets and improve reliability.
    private static List<byte> ReadMusicBytes(Stream stream, ref long absOffset, int pcmHeaderAbs)
    {
        // If we know where the PCM header begins and the stream is seekable, read the block directly.
        if (pcmHeaderAbs > 0 && stream.CanSeek)
        {
            long toReadLong = (long)pcmHeaderAbs - absOffset;
            if (toReadLong > 0 && toReadLong <= int.MaxValue)
            {
                var buf = new byte[(int)toReadLong];
                ReadExactly(stream, buf, 0, buf.Length, ref absOffset);
                return buf.ToList();
            }
            // fall-through to scanning if pcmHeaderAbs <= absOffset or too large
        }

        // Fallback: read a command at a time until the 0x80 that ends it (works for non-seekable streams).
        // The data has to be skipped over, as 0x80 is a normal value for a register.
        var musicBytes = new List<byte>();
        while (true)
        {
            int v = ReadByteOrThrow(stream, ref absOffset);
            musicBytes.Add((byte)v);
            if (v == 0x80) break;

            int dataLength;
            if (v < 0x40)
                dataLength = 1; // PSG write
            else if (v == 0x40)
            {
                // EXTCMD, the length is in the next byte
                v = ReadByteOrThrow(stream, ref absOffset);
                musicBytes.Add((byte)v);
                dataLength = v & 0x3f;
            }
            else if (v < 0x80)
                dataLength = (v & 0x3f) * 2; // FM writes
            else
                dataLength = 0; // delay

            for (var i = 0; i < dataLength; i++)
                musicBytes.Add((byte)ReadByteOrThrow(stream, ref absOffset));
        }
        return musicBytes;
    }

    // First-pass analysis: scan music bytes and record EXTCMD PCM events per instrument index.
    private static Dictionary<int, List<PcmInstrumentEvent>> AnalyzePcmInstrumentEvents(List<byte> musicBytes)
    {
        var pcmInstrumentEvents = new Dictionary<int, List<PcmInstrumentEvent>>();

        int rate = -1;
        int audio_ctrl = -1;
        int current_instrument = -1;

        int iPtr = 0;
        while (iPtr < musicBytes.Count)
        {
            int opcode = musicBytes[iPtr++];
            if (opcode >= 0x00 && opcode <= 0x3F)
            {
                // PSG write: skip next data byte
                if (iPtr < musicBytes.Count) iPtr++;
                continue;
            }
            else if (opcode == 0x40)
            {
                if (iPtr >= musicBytes.Count) break; // malformed/truncated

                int extHdr = musicBytes[iPtr++];
                int n = extHdr & 0x3F;
                if ((extHdr & 0xc0) != 0)
                {
                    var extCommand = musicBytes.Skip(iPtr).Take(n).ToArray();
                    //Console.WriteLine($"SKP : {string.Join(" ", extCommand.Select(i => $"${i:X2}"))}");

                    // skip non PCM Ext Commands
                    iPtr += n;
                    continue;
                }

                if (n > 0)
                {
                    if (iPtr + n > musicBytes.Count) break; // malformed
                    var extCommand = musicBytes.Skip(iPtr).Take(n).ToArray();
                    iPtr += n;

                    var instrument = -1;
                    for (var k = 0; k < extCommand.Length; k += 2)
                    {
                        var cmd = extCommand[k];
                        var val = extCommand[k + 1];
                        switch (cmd)
                        {
                            case 0x00:
                                audio_ctrl = val & 0x7f;
                                break;
                            case 0x01:
                                rate = val;
                                break;
                            case 0x02:
                                instrument = val + 1;
                                break;
                        }
                    }

                    var instrumentPlayEvent = instrument != -1;
                    if (instrument != -1)
                        current_instrument = instrument;

                    // record an event for the current instrument
                    var toAdd = new PcmInstrumentEvent((byte)rate, (byte)audio_ctrl, instrumentPlayEvent);

                    if (pcmInstrumentEvents.ContainsKey(current_instrument))
                    {
                        var existing = pcmInstrumentEvents[current_instrument];
                        // 29, 11
                        if (!existing.Exists(e => e.Rate == toAdd.Rate && e.AudioCtrl == toAdd.AudioCtrl && e.InstrumentEvent == toAdd.InstrumentEvent))
                            existing.Add(toAdd);
                    }
                    else
                    {
                        pcmInstrumentEvents.Add(current_instrument, new List<PcmInstrumentEvent> { toAdd });
                    }
                }

                continue;
            }
            else if (opcode >= 0x41 && opcode <= 0x7F)
            {
                int n = opcode & 0x3F;
                int bytesToSkip = 2 * n;
                iPtr += bytesToSkip;
                continue;
            }
            else if (opcode == 0x80)
            {
                // EOF
                break;
            }
            else if (opcode >= 0x81 && opcode <= 0xFF)
            {
                // Delay command; single byte
                continue;
            }
            else
            {
                // unknown opcode; treat as single byte
                continue;
            }
        }

        return pcmInstrumentEvents;
    }

    // Update the PcmContainer instruments' IsMultiRate flag based on recorded events.
    // Returns new container instance if updated; otherwise original.
    private static PcmContainer? UpdateInstrumentMultiRate(PcmContainer? pcmContainer, Dictionary<int, List<PcmInstrumentEvent>> pcmInstrumentEvents)
    {
        if (pcmContainer is null) return null;

        var updated = pcmContainer.Instruments.Select(inst =>
        {
            bool isMulti = false;
            if (pcmInstrumentEvents.TryGetValue(inst.Index, out var events))
            {
                var instrEvents = events.Where(e => e.InstrumentEvent).ToList();
                if (instrEvents.Count > 0 && instrEvents.Select(e => e.Rate).Distinct().Count() > 1)
                    isMulti = true;
            }
            return inst with { IsMultiRate = isMulti };
        }).ToList();

        return new PcmContainer(pcmContainer.LastIndex, updated);
    }

    // Build the pcmVariableRate table from recorded events and instrument properties.
    private static Dictionary<int, PcmVariableRate> BuildPcmVariableRateTable(PcmContainer? pcmContainer, Dictionary<int, List<PcmInstrumentEvent>> pcmInstrumentEvents, List<int> playbackTicks)
    {
        var pcmVariableRate = new Dictionary<int, PcmVariableRate>();

        if (pcmContainer is null)
        {
            // If no pcm container, only non-instrument events could create entries (not applicable here)
            return pcmVariableRate;
        }

        foreach (var kv in pcmInstrumentEvents)
        {
            int instIndex = kv.Key;
            var events = kv.Value;
            var inst = pcmContainer.Instruments.Find(ii => ii.Index == instIndex);

            foreach (var ev in events)
            {
                bool shouldAddRate = false;
                if (inst is not null)
                {
                    if (ev.InstrumentEvent && inst.IsMultiRate) shouldAddRate = true;
                    if (!ev.InstrumentEvent) shouldAddRate = true;
                }
                else
                {
                    // instrument not found, keep old behaviour: add for non-instrument events
                    if (!ev.InstrumentEvent) shouldAddRate = true;
                }

                // compute frame count using playbackTicks and instrument properties
                int multiplier = 1;
                if (inst is not null)
                    multiplier = (inst.Is16Bit ? 2 : 1) * (inst.IsStereo ? 2 : 1);

                int idx = ev.Rate * multiplier;

                if (idx < 0 || idx >= playbackTicks.Count)
                    throw new Exception("calculated index is out of bounds");

                if (shouldAddRate)
                {
                    var toAddRate = new PcmVariableRate(ev.Rate, (byte)playbackTicks[idx]);
                    if (!pcmVariableRate.Values.Any(e => e.Rate == toAddRate.Rate && e.FrameCount == toAddRate.FrameCount))
                        pcmVariableRate.Add(pcmVariableRate.Count, toAddRate);
                }
                else
                {
                    if (inst != null)
                    {
                        inst.Rate = ev.Rate;
                        inst.BlockPerFrame = (byte)(playbackTicks[idx]);
                    }
                }
            }
        }

        return pcmVariableRate;
    }

    // Second pass: build ZsmBlocks from music bytes using pcmVariableRate table and include/exclude EXTCMD as configured.
    private List<ZsmBlock> BuildBlocksFromMusicBytes(List<byte> musicBytes, long musicStartAbs, PcmContainer? pcmContainer, List<int> playbackTicks)
    {
        var blocks = new List<ZsmBlock>();
        using var current = new MemoryStream();

        int ptr = 0;
        long currBlockStartIndex = 0; // in musicBytes (index)

        int rate = -1;
        int audio_ctrl = -1;
        int current_instrument = -1;
        int rateIndex = -1;
        var instrumentPlayEvent = false;
        //Console.WriteLine();

        while (ptr < musicBytes.Count)
        {
            int opcode = musicBytes[ptr++];
            if (opcode >= 0x00 && opcode <= 0x3F)
            {
                // PSG write: include opcode and data byte
                //Console.Write($"PSG : ${opcode:X2}");
                current.WriteByte((byte)opcode);
                if (ptr < musicBytes.Count)
                {
                    //Console.Write($" ${musicBytes[ptr]:X2}");
                    current.WriteByte(musicBytes[ptr++]);
                }
                //Console.WriteLine();
                continue;
            }
            else if (opcode == 0x40)
            {
                // EXTCMD
                if (ptr >= musicBytes.Count) break;

                //Console.WriteLine($"<<< : ${opcode:X2}");
                //Console.WriteLine($"<<< : ${musicBytes[ptr]:X2}");

                int extHdr = musicBytes[ptr++];
                int n = extHdr & 0x3F;
                if ((extHdr & 0xc0) != 0)
                {
                    var extCommand = musicBytes.Skip(ptr).Take(n).ToArray();
                    //Console.WriteLine($"SKP : {string.Join(" ", extCommand.Select(i => $"${i:X2}"))}");

                    // skip non PCM Ext Commands
                    ptr += n;
                    continue;
                }


                if (_includeExtCmds)
                {
                    // include opcode, ext header and ext bytes
                    current.WriteByte((byte)opcode);
                    current.WriteByte((byte)extHdr);
                    for (int k = 0; k < n && ptr < musicBytes.Count; k++)
                    {
                        current.WriteByte(musicBytes[ptr++]);
                    }
                }
                else
                {
                    if (n > 0)
                    {
                        if (ptr + n > musicBytes.Count) break;
                        var extCommand = musicBytes.Skip(ptr).Take(n).ToArray();
                        //Console.WriteLine($"<<< : {string.Join(" ", extCommand.Select(i => $"${i:X2}"))}");
                        ptr += n;

                        var instrument = -1;
                        for (var k = 0; k < extCommand.Length; k += 2)
                        {
                            var cmd = extCommand[k];
                            var val = extCommand[k + 1];
                            switch (cmd)
                            {
                                case 0x00:
                                    audio_ctrl = val & 0x7f;
                                    break;
                                case 0x01:
                                    rate = val;
                                    break;
                                case 0x02:
                                    instrument = val + 1;
                                    break;
                            }
                        }

                        instrumentPlayEvent = instrumentPlayEvent || instrument != -1;
                        if (instrument != -1)
                            current_instrument = instrument;

                        var actInstrument = pcmContainer?.Instruments.Find(inst => inst.Index == current_instrument);
                        if (actInstrument == null && instrument != -1)
                            throw new Exception("Cannot find instrument");

                        if (actInstrument != null)
                        {
                            if (actInstrument.IsMultiRate || !instrumentPlayEvent)
                            {
                                int multiplier = (actInstrument.Is16Bit ? 2 : 1) * (actInstrument.IsStereo ? 2 : 1);
                                int idx = rate * multiplier;
                                int frameCount = (idx >= 0 && idx < playbackTicks.Count) ? playbackTicks[idx] : 0;
                                var toAddRate = new PcmVariableRate((byte)rate, (byte)frameCount);

                                // Find index in pcmVariableRate that matches
                                var found = pcmContainer!.PcmVariableRates.FirstOrDefault(kv => kv.Value.Rate == toAddRate.Rate && kv.Value.FrameCount == toAddRate.FrameCount);
                                if (!found.Equals(default(KeyValuePair<int, PcmVariableRate>)))
                                    rateIndex = found.Key;
                            }
                        }
                        else
                        {
                            // actInstrument == null: if this is non-instrument event, we still may have built a pcmVariableRate entry earlier
                            if (!instrumentPlayEvent && pcmContainer is not null)
                            {
                                var toAddRate = new PcmVariableRate((byte)rate, (byte)(playbackTicks[Math.Min(rate, playbackTicks.Count - 1)]));
                                var found = pcmContainer.PcmVariableRates.FirstOrDefault(kv => kv.Value.Rate == toAddRate.Rate && kv.Value.FrameCount == toAddRate.FrameCount);
                                if (!found.Equals(default(KeyValuePair<int, PcmVariableRate>)))
                                    rateIndex = found.Key;
                            }
                        }

                        // Write compacted EXTCMD representation (original behavior)

                        //Console.Write("PCM : $40");
                        current.WriteByte(0x40); // PCM

                        //var actInstrument = pcmContainer?.Instruments.Find(inst => inst.Index == current_instrument);
                        //if (actInstrument == null && current_instrument != -1)
                        //    throw new Exception("Cannot find instrument");

                        if (instrumentPlayEvent)
                        {
                            //Console.Write($" ${(byte)(actInstrument is not null ? ((actInstrument.Index << 4) + (audio_ctrl & 0x0f)) : (audio_ctrl & 0x0f)):X2}");
                            current.WriteByte((byte)(actInstrument is not null ? ((actInstrument.Index << 4) + (audio_ctrl & 0x0f)) : (audio_ctrl & 0x0f)));
                            if (actInstrument != null && actInstrument.IsMultiRate)
                            {
                                //Console.Write($" ${rateIndex:X2}");
                                current.WriteByte((byte)(rateIndex));
                            }
                        }
                        else
                        {
                            //Console.Write($" ${audio_ctrl & 0x0f:X2}");
                            //Console.Write($" ${rateIndex:X2}");
                            //                            Console.Write($" ${0xfe:X2}");
                            current.WriteByte((byte)(audio_ctrl & 0x0f));
                            current.WriteByte((byte)(rateIndex));
                            //                            current.WriteByte((byte)0xfe);
                        }
                        //Console.WriteLine();
                    }
                }
                continue;
            }
            else if (opcode >= 0x41 && opcode <= 0x7F)
            {
                // FM write: lower 6 bits = n, followed by 2*n bytes (reg/value pairs)
                int n = opcode & 0x3F;
                int bytesToRead = 2 * n;
                // include opcode and following register/value bytes
                //Console.Write($"FM: ${opcode:X2}");
                current.WriteByte((byte)opcode);
                for (int k = 0; k < bytesToRead && ptr < musicBytes.Count; k++)
                {
                    current.WriteByte(musicBytes[ptr++]);
                    //Console.Write($" {musicBytes[ptr]:X2}");
                }
                //Console.WriteLine();
                continue;
            }
            else if (opcode == 0x80)
            {
                //Console.WriteLine("EOF");
                // EOF music stream marker - treat as pause terminator; finalize current block (if any)
                current.WriteByte((byte)opcode);

                // block start absolute offset is musicStartAbs + currBlockStartIndex
                long absBlockStart = musicStartAbs + currBlockStartIndex;
                FinalizeCurrentBlock(blocks, current, absBlockStart, endsWithPause: true, pauseTicks: -1);

                break;
            }
            else if (opcode >= 0x81 && opcode <= 0xFF)
            {
                //if (hasPcm)
                //{
                //    Console.WriteLine("needs to be reflected in the init pass");
                //    Console.Write("PCM : $40");
                //    current.WriteByte(0x40); // PCM

                //    var actInstrument = pcmContainer?.Instruments.Find(inst => inst.Index == current_instrument);
                //    if (actInstrument == null && current_instrument != -1)
                //        throw new Exception("Cannot find instrument");

                //    if (instrumentPlayEvent)
                //    {
                //        Console.Write($" ${(byte)(actInstrument is not null ? ((actInstrument.Index << 4) + (audio_ctrl & 0x0f)) : (audio_ctrl & 0x0f)):X2}");
                //        current.WriteByte((byte)(actInstrument is not null ? ((actInstrument.Index << 4) + (audio_ctrl & 0x0f)) : (audio_ctrl & 0x0f)));
                //        if (actInstrument != null && actInstrument.IsMultiRate)
                //        {
                //            Console.Write($" ${rateIndex:X2}");
                //            current.WriteByte((byte)rateIndex);
                //        }
                //    }
                //    else
                //    {
                //        Console.Write($" ${audio_ctrl & 0x0f:X2}");
                //        Console.Write($" ${rateIndex:X2}");
                //        Console.Write($" ${0xfe:X2}");
                //        current.WriteByte((byte)(audio_ctrl & 0x0f));
                //        current.WriteByte((byte)rateIndex);
                //        current.WriteByte((byte)0xfe);
                //    }
                //    Console.WriteLine();
                //}

                // Delay command; value = lower 7 bits
                int ticks = opcode & 0x7F;
                current.WriteByte((byte)opcode);
                //Console.WriteLine($"EOL : ${opcode:X2}");
                //Console.WriteLine("------- EOL -------");
                if (ticks >= _minPauseTicks)
                {
                    // finalize block including this delay byte
                    long absBlockStart = musicStartAbs + currBlockStartIndex;
                    FinalizeCurrentBlock(blocks, current, absBlockStart, endsWithPause: true, pauseTicks: ticks);

                    // prepare for next block
                    currBlockStartIndex = ptr; // next byte index in musicBytes
                }

                instrumentPlayEvent = false;
                rateIndex = -1;

                continue;
            }
            else
            {
                // unknown opcode (should not happen by spec), treat it as single byte and include it
                current.WriteByte((byte)opcode);
                continue;
            }
        }

        return blocks;
    }

    private static void FinalizeCurrentBlock(List<ZsmBlock> blocks, MemoryStream current, long startOffset, bool endsWithPause, int pauseTicks)
    {
        var arr = current.ToArray();
        int len = arr.Length;
        blocks.Add(new ZsmBlock(startOffset, len, arr, endsWithPause, pauseTicks));
        current.SetLength(0);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static int ReadLe24(byte[] buf, int start)
    {
        return buf[start] | (buf[start + 1] << 8) | (buf[start + 2] << 16);
    }

    private static void ReadExactly(Stream s, byte[] buffer, int offset, int count, ref long absOffset)
    {
        int read;
        int pos = offset;
        int remaining = count;
        while (remaining > 0 && (read = s.Read(buffer, pos, remaining)) > 0)
        {
            pos += read;
            remaining -= read;
            absOffset += read;
        }
        if (remaining != 0) throw new EndOfStreamException("Unexpected end of stream while reading header/data");
    }

    private static void ReadAndWrite(Stream s, MemoryStream dst, int count, ref long absOffset)
    {
        const int BufSize = 4096;
        var buf = new byte[Math.Min(BufSize, Math.Max(1, count))];
        int remaining = count;
        while (remaining > 0)
        {
            int toRead = Math.Min(buf.Length, remaining);
            int r = s.Read(buf, 0, toRead);
            if (r == 0) throw new EndOfStreamException("Unexpected end of stream while reading command arguments");
            dst.Write(buf, 0, r);
            remaining -= r;
            absOffset += r;
        }
    }

    private static void ReadAndDiscard(Stream s, int count, ref long absOffset)
    {
        const int BufSize = 4096;
        var buf = new byte[Math.Min(BufSize, Math.Max(1, count))];
        int remaining = count;
        while (remaining > 0)
        {
            int toRead = Math.Min(buf.Length, remaining);
            int r = s.Read(buf, 0, toRead);
            if (r == 0) throw new EndOfStreamException("Unexpected end of stream while reading command arguments");
            remaining -= r;
            absOffset += r;
        }
    }

    private static int ReadByteOrThrow(Stream s, ref long absOffset)
    {
        int v = s.ReadByte();
        if (v < 0) throw new EndOfStreamException("Unexpected end of stream while parsing ZSM commands");
        absOffset++;
        return v;
    }
}
