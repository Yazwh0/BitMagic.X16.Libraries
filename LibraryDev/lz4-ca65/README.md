# Lz4 for ca65

The Lz4 library exported to ca65 with [BitMagic.Ca65Export](https://github.com/Yazwh0/BitMagic.Ca65Export), and a ca65 program that links it and checks it decompresses correctly.

## The harness

[src/main.bmasm](src/main.bmasm) builds the library on its own, with its settings chosen in C# (read from RAM, write to RAM, 512 compressed bytes a call), and adds three routines for ca65 code:

| Routine | |
| --- | --- |
| `lz4_init` | `r0`: the compressed data. `.YYXX`: its length. |
| `lz4_to_ram` | `.YYXX`: where to write the output. |
| `lz4_decompress` | Carry clear to read the next 512 compressed bytes. Returns carry set once it's all done. |

`lz4_to_ram` calls the library's own `Lz4.ChangeToRam`, then overwrites the address, so the destination can be chosen when it runs.

## Export it

```sh
bmca65 project.json ca65/lz4.s --segment ZP=ZEROPAGE --segment Bss=BSS --segment Code=CODE --export Main:lz4_init=lz4_init --export Main:lz4_to_ram=lz4_to_ram --export Main:lz4_decompress=lz4_decompress --verify
ca65 -g -o ca65/lz4.o ca65/lz4.s
```

`--verify` links the export where BitMagic built it and checks it's the same, byte for byte. [ca65/same-addresses.cfg](ca65/same-addresses.cfg) does the same by hand, against the harness's own `app/LZ4CODE.BIN`.

## The test

[ca65/test/test.s](ca65/test/test.s) decompresses [testdata.inc](ca65/test/testdata.inc) with the library to `$6000`, compares it with the original, and prints `LZ4 PASS` or `LZ4 FAIL`. It links with cc65's stock config, which puts the library at different addresses from the harness:

```sh
cd ca65
ca65 -g -o lz4.o lz4.s
cl65 -t cx16 -C cx16-asm.cfg -u __EXEHDR__ -g -Wl --dbgfile,LZ4TEST.dbg -o LZ4TEST.PRG test/test.s lz4.o
```

`testdata.inc` is made by [lz4data](ca65/test/lz4data/Program.cs), which compresses the same text as `LibraryDev/lz4` with K4os.Compression.LZ4: `dotnet run -- ../testdata.inc` in that folder.

Build from the `ca65` folder: the export's line info refers to the library's `.bmasm` files relative to there, and the debug file's paths are all relative to where `ld65` ran.

## Debugging

[ca65/project.json](ca65/project.json) debugs the test program in BitMagic. Open the `ca65` folder in VSCode, put a breakpoint on `jsr lz4_init` in `test/test.s`, and press `F5`. Stepping in goes into the harness's `src/main.bmasm`, then the library's own `Libraries/Lz4/lz4.bmasm`.

See [Using an Exported Library](https://bitmagic.org/ca65/using-an-export) for all of it, step by step.
