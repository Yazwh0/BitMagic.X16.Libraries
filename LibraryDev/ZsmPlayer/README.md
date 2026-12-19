# ZsmPlayer Test

Tests the two [ZsmPlayer](../../Libraries/ZsmPlayer) players, Tiny and Tinier, by playing a track.

Both play `AUDIOPCM.BIN`, a ZSM file with PSG and PCM. Each test loads the track into RAM bank 2, then calls `tick` once a frame from a line interrupt. The display is turned off, and the border is white while `tick` runs, so the band shows how much of the frame the player takes.

## The Versions

| | Tiny | Tinier |
| - | ---- | ------ |
| Source | `src/tiny.bmasm` | `src/tinier.bmasm` |
| Project | `tiny.json` | `tinier.json` |
| Plays | `AUDIOPCM.BIN` as it is | `AUDCOMP.BIN`, made from `AUDIOPCM.BIN` by ZSM Compress while it builds |
| Built with | PSG, YM, extended commands, ZP, RAM bank 2 | PSG, PCM, ZP, RAM bank 2 |
| PCM | Skipped | Played |

Tiny has no PCM support, so it plays the track's PSG parts and skips its PCM.

Tinier includes [ZsmCompress.cs](../../Apps/ZsmCompress/ZsmCompress.cs) into the build, compresses the track and writes `AUDCOMP.BIN`, then places the instrument code the compressor makes after the player.

## Running It

Open `ZsmPlayer.code-workspace` (or this folder) in VS Code. In Run and Debug, pick one of:

- **Tinier (PCM)**: runs `tinier.json`.
- **Tiny**: runs `tiny.json`.

Each project puts its track on the SD card and boots its own program, `TINIER.PRG` or `TINY.PRG`.

To run one from the command line or another tool, launch its project file, eg `tiny.json`.

## Files

| File | Description |
| ---- | ----------- |
| `AUDIOPCM.BIN` | The test track, a ZSM file with PCM. |
| `AUDIO.BIN` | A ZSM file without PCM. Also used by the [Packer test](../Packer). |
| `AUDCOMP.BIN` | The compressed track Tinier plays. Remade on every Tinier build. |
