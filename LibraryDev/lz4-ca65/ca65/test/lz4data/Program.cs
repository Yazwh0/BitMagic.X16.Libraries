using K4os.Compression.LZ4;
using System.Text;

// Makes testdata.inc for the ca65 test: dotnet run -- ../testdata.inc
// The same text as LibraryDev/lz4's test, twice.
var input = Encoding.UTF8.GetBytes("LZ4 TEST START aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb cccccccccccccccccccccccccccccccccccccccc LZ4-LZ4-LZ4-LZ4-LZ4-LZ4-LZ4-LZ4 The quick brown fox jumps over the lazy dog. The quick brown fox jumps over the lazy dog. The quick brown fox jumps over the lazy dog. END-OF-BLOCK-123");
input = input.Concat(input).ToArray();

var compressed = new byte[LZ4Codec.MaximumOutputSize(input.Length)];
var length = LZ4Codec.Encode(input, 0, input.Length, compressed, 0, compressed.Length, LZ4Level.L12_MAX);
Array.Resize(ref compressed, length);

static string Bytes(byte[] data) => string.Join("\n", data.Chunk(16).Select(c => "    .byte " + string.Join(", ", c.Select(b => $"${b:X2}"))));

var sb = new StringBuilder();
sb.AppendLine("; Made by the lz4data tool: the LibraryDev/lz4 test text, compressed with K4os.Compression.LZ4 (L12_MAX).");
sb.AppendLine($"COMPRESSED_LENGTH = {compressed.Length}");
sb.AppendLine($"ORIGINAL_LENGTH = {input.Length}");
sb.AppendLine();
sb.AppendLine("compressed:");
sb.AppendLine(Bytes(compressed));
sb.AppendLine();
sb.AppendLine("original:");
sb.AppendLine(Bytes(input));
File.WriteAllText(args[0], sb.ToString());
Console.WriteLine($"{input.Length} bytes compressed to {compressed.Length}.");
