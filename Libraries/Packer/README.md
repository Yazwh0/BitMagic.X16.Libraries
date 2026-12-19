# Packer

Packer bundles files into one LZ4 compressed data file when your program is built, and generates the code that unpacks it on the X16 straight into VRAM and banked RAM.

It's used with the [Lz4](../Lz4) and [Fastdos](../Fastdos) libraries: Fastdos reads the bundle from the SD card a sector at a time, and Lz4 decompresses it as it goes.

## Setting Up

Packer needs Lz4 and Fastdos built to read from the SD card:

```c#
import Packer="Libraries/Packer/packer.bmasm";
import FastDos="Libraries/Fastdos/fastdos.bmasm";
import Lz4="Libraries/Lz4/lz4.bmasm";

Lz4.Create().FromSpi().ToVram().ToRam().WithReadLengthXY().Build();
FastDos.Create().WithRamBank(dosRamBank).Build();
```

`ToVram()` and `ToRam()` are only needed if the bundle has parts going there. Don't unpack anything to Fastdos's RAM bank.

## Reference: Build Time

These are C# calls, made in your `bmasm` file while it builds.

### Packer.Creating(filename)

Starts a bundle.

```c#
var packed = Packer.Creating(@"..\app\DATA.BIN")
    .ToVram(@"..\IMAGE.BIN", 0x00000)
    .ToBankedRam(@"..\MUSIC.BIN", 3)
    .Write();
```

| | |
| - | - |
| **Input** | `filename`: where the bundle will be written. |
| **Returns** | A `PackedBundle`, to add files to. |

### PackedBundle.ToVram

Adds a part to be unpacked to VRAM.

```c#
.ToVram(@"..\IMAGE.BIN", 0x00000)       // a file
.ToVram("tiles", tileData, 0x19000)     // or a byte[] made in the build
```

| | |
| - | - |
| **Input** | `fileName`: the file to add.<br>Or `name` and `data`: a name for the part, and its bytes.<br>`destinationAddress`: the VRAM address, 17 bit. Default `0x00000`. |
| **Returns** | The bundle. |

### PackedBundle.ToBankedRam

Adds a part to be unpacked to banked RAM. It's split across as many banks as it needs.

```c#
.ToBankedRam(@"..\MUSIC.BIN", 3)                  // banks 3 onwards, from $a000
.ToBankedRam("level", levelData, 10, 0xb000)      // bank 10 from $b000, then bank 11 from $a000...
```

| | |
| - | - |
| **Input** | `fileName`: the file to add.<br>Or `name` and `data`: a name for the part, and its bytes.<br>`bank`: the first RAM bank.<br>`destinationAddress`: the address in the first bank. Default `0xa000`. |
| **Returns** | The bundle. |

### PackedBundle.Write()

Compresses each part with LZ4 at its highest level, and writes the bundle.

| | |
| - | - |
| **Returns** | The bundle, to pass to `GenerateUnpack`. |

It prints the size of each part and the total, eg:

```
Packed vramtest:0 - 20,000 bytes -> 8,129 bytes. 40.6%
Packed AUDIO.BIN:2 - 8,192 bytes -> 1,775 bytes. 21.7%
Total 58,761 bytes -> 16,924 bytes. 28.8%
```

The bundle has no header: the sizes and destinations are built into the unpack code instead. So the data file only works with the program built alongside it, and both need rebuilding when any of the files change.

### PackedBundle.PackedLength(name)

| | |
| - | - |
| **Input** | `name`: a part's name, or its filename without the folder. |
| **Returns** | The part's compressed size, in bytes. For banked RAM, the size of the first bank's part. |

### Packer.GenerateUnpack(bundle, prefix, packNumber, callBack)

Generates `Packer:unpack`, the proc that unpacks the bundle. It ends in `rts`, so place it away from your main code and `jsr` to it.

```c#
Packer.GenerateUnpack(packed);
Packer.GenerateUnpack(packed, prefix: "Level1", callBack: "keep_playing");
```

| | |
| - | - |
| **Input** | `bundle`: the bundle from `Write()`.<br>`prefix`: added to the proc's name, eg `Packer:unpackLevel1`, so more than one bundle can be unpacked in the same program. Default none.<br>`packNumber`: not used yet.<br>`callBack`: a label to call after each sector is read. Default none. |

## Reference: Run Time

### Packer:unpack

Unpacks the whole bundle. The name has the `prefix` added, if one was given.

```asm
    jsr Packer:unpack
```

| | |
| - | - |
| **Input** | The bundle file is open with `FastDos:open_file`, and `FastDos:wait_for_data` has returned. |
| **Output** | Every part unpacked. |
| **Changes** | `.A`, `.X`, `.Y`, `RAM_BANK`.<br>VERA's `ADDR0`, `ADDR1` and `CTRL`, if anything goes to VRAM. |

### The callback

If `GenerateUnpack` is given a `callBack`, that label is called with `jsr` after each 512 byte sector is read. Use it to keep something going during a long load, such as music.

| | |
| - | - |
| **Input** | None. |
| **Must keep** | `RAM_BANK`, VERA's `ADDR0` and `ADDRSEL` at 0. |
| **Can change** | `.A`, `.X`, `.Y`. |

It mustn't use the SD card.

## Example

```asm
    jsr FastDos:initialise      ; also sets RAM_BANK to Fastdos's bank

    ldx #<filename
    ldy #>filename
    jsr FastDos:open_file       ; open DATA.BIN
    bcc +

    .exception                  ; file not found
    brk

.:  jsr FastDos:wait_for_data
    jsr Packer:unpack           ; unpack everything

    ; ...

.filename:
    BM.Bytes(BM.StringToPetscii("DATA    BIN"));

Packer.GenerateUnpack(packed);
```

[LibraryDev/Packer](../../LibraryDev/Packer) has the full test: it packs a test pattern into VRAM and a ZSM file into banked RAM, then unpacks them. The data can be checked against the source files in the debugger.

## License

MIT. See the [LICENSE](../../LICENSE) file.
