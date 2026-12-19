# BitMagic X16 Libraries

A selection of libraries for the Commander X16, written in BitMagic's `bmasm`.

Each library is built to suit your program: you set it up with a `Create()...Build()` call, and only the code you need is generated.

## Libraries

| Library | Description |
| ------- | ----------- |
| [ZsmPlayer](Libraries/ZsmPlayer) | Small, fast ZSM music players: Tiny for standard ZSM files, Tinier for a compressed format with PCM. |
| [Lz4](Libraries/Lz4) | LZ4 decompression to RAM or VRAM, reading from RAM or the SD card. |
| [Fastdos](Libraries/Fastdos) | Fast file reading from the SD card's FAT32 file system, sector by sector. |
| [Packer](Libraries/Packer) | Packs files into one LZ4 compressed bundle at build time, and generates the code to unpack it into VRAM and banked RAM. Uses Lz4 and Fastdos. |

## Apps

| App | Description |
| --- | ----------- |
| [ZsmCompress](Apps/ZsmCompress) | Command line tool to make the compressed ZSM files that ZSM Tinier plays. |

## Library Development

[LibraryDev](LibraryDev) has test programs for ZsmPlayer, Lz4 and Packer (which also uses Fastdos). Each is a BitMagic project that can be run in VS Code.

## License

MIT. See the [LICENSE](LICENSE) file.
