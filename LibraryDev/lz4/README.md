# Lz4 Test

Tests the [Lz4](../../Libraries/Lz4) library decompressing from RAM to RAM.

While it builds, `src/main.bmasm` compresses a test string (a mix of repeats and plain text, doubled up to 888 bytes) with the K4os LZ4 package and puts the result in the program at `Main:data`.

The decompressor is built with:

```c#
Lz4.Create().FromRam("Main:data").ToRam().WithReadLength(512).WithDebugging().Build();
```

So the test also covers decompressing in steps: the compressed data is read 512 bytes at a time, with `decompress` called until the carry is set.

## Running It

Open this folder in VS Code and run **Debug Application**, or launch `project.json`.

The program stops on the `stp` once it's done. The decompressed string is then at `$1000` in RAM, and should match the input exactly: it starts `LZ4 TEST START` and ends `END-OF-BLOCK-123`, with nothing written after it.
