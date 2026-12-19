# Lz4

An LZ4 decompressor for the X16. It reads compressed data from RAM or the SD card, and writes to RAM or VRAM.

Decompression can be done in steps, a set number of input bytes at a time. This is what lets it decompress straight from the SD card, one sector at a time.

## Making the Compressed Data

The data is in the LZ4 block format, as made by `LZ4Codec.Encode` in the [K4os.Compression.LZ4](https://www.nuget.org/packages/K4os.Compression.LZ4) package. It can be used in your `bmasm` file while it builds:

```c#
nuget K4os.Compression.LZ4, 1.3.8;
using K4os.Compression.LZ4;

var compressed = new byte[LZ4Codec.MaximumOutputSize(input.Length)];
var length = LZ4Codec.Encode(input, 0, input.Length, compressed, 0, compressed.Length, LZ4Level.L12_MAX);
Array.Resize(ref compressed, length);
```

## Building the Decompressor

```c#
import Lz4="Libraries/Lz4/lz4.bmasm";

Lz4.Create().FromRam("Main:data").ToRam().WithReadLength(512).Build();
```

`Create()...Build()` must be called before the code is placed, or the build stops with an error. The code goes after your main file's code, unless you place it yourself with `place Lz4.code`.

| Option | Description |
| ------ | ----------- |
| `FromRam(label)` | Read the compressed data from RAM, starting at `label`. |
| `FromSpi()` | Read the compressed data from `SPI_DATA`, ie the SD card. |
| `ToRam()` | Include the code to write to RAM. |
| `ToVram()` | Include the code to write to VRAM. |
| `WithReadLength(length)` | Read `length` input bytes per `decompress` call. |
| `WithReadLengthXY()` | Pass the number of input bytes to read to each `decompress` call in `.YYXX`. |
| `WithDebugging()` | Clear some values that aren't needed, to make debugging easier. |

Use one of `FromRam` or `FromSpi`, one of `WithReadLength` or `WithReadLengthXY`, and at least one of `ToRam` or `ToVram`.

It uses 6 bytes of the ZP and 10 bytes in the `Bss` segment.

## Reference

The code is in the *Lz4* scope.

### Lz4:decompress_init

Starts a new decompression.

```asm
    ldx #<compressed_length
    ldy #>compressed_length
    jsr Lz4:decompress_init
```

| | |
| - | - |
| **Input** | `.YYXX`: the length of the compressed data, in bytes. |
| **Output** | None. |
| **Changes** | `.A` (with `FromRam`). |

With `FromRam`, it also sets the read position back to the start of the data.

### Lz4:decompress

Decompresses until it has read the read length's worth of input bytes, or reaches the end of the compressed data.

```asm
.loop:
    jsr Lz4:decompress
    bcc loop                ; more to do
```

| | |
| - | - |
| **Input** | `.YYXX`: the number of input bytes to read (with `WithReadLengthXY`).<br>Carry (with `WithReadLength`): clear to read a new batch of input bytes, set to carry on with the bytes left in the current batch. |
| **Output** | Carry clear: the input bytes ran out, call it again for more.<br>Carry set: the data is all decompressed. |
| **Changes** | `.A`, `.X`, `.Y`.<br>Writing to VRAM: VERA's `ADDR0` and `ADDR1`, and `CTRL` is left at 0. |

The destination must be set with `ChangeToRam` or `ChangeToVram` before the first call.

With `WithReadLength`, carrying on with the current batch is for when a decompression finishes part way through an SD card sector, and the next one starts with the rest of that sector.

### Lz4.ChangeToRam(address)

Template call: generates the code to switch the output to RAM, and to set the address to write to.

```c#
Lz4.ChangeToRam(0x1000);
```

| | |
| - | - |
| **Input** | `address`: the RAM address to write to, a number or a label. |
| **Changes** | `.A`. |

Needs the code built with `ToRam()`. Call this (or `ChangeToVram`) before the first `decompress`, even when the code is only built for RAM.

Output is written in a straight line from `address`. It doesn't move to the next RAM bank, so data going to banked RAM has to be split into 8K parts, which is what [Packer](../Packer) does. Set `RAM_BANK` yourself.

### Lz4.ToRam(address)

Template call: generates the code to set the RAM address to write to, without switching the output to RAM.

| | |
| - | - |
| **Input** | `address`: the RAM address to write to. |
| **Changes** | `.A`. |

Use this between decompressions once `ChangeToRam` has been used.

### Lz4.ChangeToVram(address)

Template call: generates the code to switch the output to VRAM, and to set the address to write to.

```c#
Lz4.ChangeToVram(0x00000);
```

| | |
| - | - |
| **Input** | `address`: the VRAM address to write to, 17 bit. |
| **Changes** | `.A`, VERA's `ADDR0`. |

Needs the code built with `ToVram()`. VERA's `ADDRSEL` must be 0 when it runs, as it sets the address through `ADDRx`.

Output is written through data port 0, with an increment of 1.

### Lz4.ToVram(address)

Template call: generates the code to set the VRAM address to write to, without switching the output to VRAM.

| | |
| - | - |
| **Input** | `address`: the VRAM address to write to, 17 bit. |
| **Changes** | `.A`, VERA's `ADDR0`. |

As with `ChangeToVram`, `ADDRSEL` must be 0.

## Example

```c#
Lz4.Create().FromRam("Main:data").ToRam().WithReadLength(512).Build();
```

```asm
    ldx #<@(length)
    ldy #>@(length)
    jsr Lz4:decompress_init

    Lz4.ChangeToRam(0x1000);

.decompress_loop:
    jsr Lz4:decompress
    bcc decompress_loop
```

[LibraryDev/lz4](../../LibraryDev/lz4) has the full test: it compresses a string while it builds, then decompresses it to RAM at `$1000`.

## License

MIT. See the [LICENSE](../../LICENSE) file.
