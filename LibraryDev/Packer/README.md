# Packer Test

Tests the [Packer](../../Libraries/Packer) library, and with it [Lz4](../../Libraries/Lz4) reading from the SD card and [Fastdos](../../Libraries/Fastdos).

While it builds, `src/main.bmasm` makes a bundle, `app/DATA.BIN`, with two parts:

- **VRAM:** a 20,000 byte test pattern, unpacked to VRAM at `$01000`. It's also written to `app/VRAMTEST.BIN`, to check against.
- **Banked RAM:** the ZsmPlayer test's [AUDIO.BIN](../ZsmPlayer/AUDIO.BIN), 38,761 bytes, unpacked to RAM banks 2 to 6 from `$a000`.

`DATA.BIN` is put on the SD card. The program opens it with Fastdos, then calls `Packer:unpack` to unpack both parts.

The parts are sized so that the first one finishes part way through a sector, so the test also covers the next part starting from the rest of that sector.

## Running It

Open this folder in VS Code and run **Debug Application**, or launch `project.json`.

The program stops on the `stp` once it's done. Then check:

- VRAM from `$01000` matches `app/VRAMTEST.BIN`.
- RAM banks 2 to 6, from `$a000`, match `AUDIO.BIN`: 8K in each of banks 2 to 5, and the last 5,993 bytes in bank 6.

If `DATA.BIN` can't be found, it stops with an exception at the `brk` after `open_file`.
