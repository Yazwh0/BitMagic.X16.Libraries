# Fastdos

Fast file reading from the SD card for the X16. It reads the FAT32 file system itself and talks to the SD card directly over SPI, one 512 byte sector at a time, which is much faster than going through the KERNAL.

It's made for streaming data in while a program runs, such as with the [Lz4](../Lz4) decompressor and the [Packer](../Packer) library.

## Building the Code

```c#
import FastDos="Libraries/Fastdos/fastdos.bmasm";

FastDos.Create().WithRamBank(1).Build();
```

| Option | Description |
| ------ | ----------- |
| `WithRamBank(bank)` | The RAM bank Fastdos keeps its data in. Default 2. |

`Create()...Build()` is optional. The code goes after your main file's code, unless you place it yourself with `place FastDos.code`.

It uses 4 bytes of the ZP and its own RAM bank. The bank holds the card's details, the current sector (at `$ae00`) and the open file's cluster chain, so don't use it for anything else. The bank number is `FastDos:temp_bank`.

## Reference

The code is in the *FastDos* scope.

Apart from `initialise`, `RAM_BANK` must be Fastdos's bank when calling these. While a file is being read, don't use the KERNAL's disk routines, as they share the SD card.

### FastDos:initialise

Reads the SD card's partition details and the current directory. Call this once, before anything else.

```asm
    jsr FastDos:initialise
```

| | |
| - | - |
| **Input** | None. |
| **Output** | None. |
| **Changes** | `.A`, `.X`, `.Y`. `RAM_BANK` is set to Fastdos's bank. |

This uses the KERNAL, so call it while the KERNAL's disk routines still work normally. Everything after it talks to the card directly.

### FastDos:open_file

Opens a file in the current directory, and asks the card for its first sector.

```asm
    ldx #<filename
    ldy #>filename
    jsr FastDos:open_file
    bcs not_found
    ; ...

.filename:
    BM.Bytes(BM.StringToPetscii("DATA    BIN"));
```

| | |
| - | - |
| **Input** | `.YYXX`: pointer to the filename, 11 characters of PETSCII in the 8.3 form, with the name padded with spaces. |
| **Output** | Carry clear: the file is open.<br>Carry set: the file wasn't found. |
| **Changes** | `.A`, `.X`, `.Y`. |

Follow it with `wait_for_data` before reading the first sector.

### FastDos:wait_for_data

Waits for the card to be ready with the sector asked for.

```asm
    jsr FastDos:wait_for_data
```

| | |
| - | - |
| **Input** | None. |
| **Output** | The sector's 512 bytes are ready to read from `SPI_DATA`, followed by 2 CRC bytes. |
| **Changes** | `.A`. |

It waits until the card is ready, with no time limit.

### FastDos:read_next_sector

Asks the card for the next sector of the file, following the cluster chain.

```asm
    lda SPI_DATA            ; the CRC bytes from the sector just read
    lda SPI_DATA
    jsr FastDos:read_next_sector
    jsr FastDos:wait_for_data
```

| | |
| - | - |
| **Input** | The current sector has been read, including its 2 CRC bytes. |
| **Output** | None. |
| **Changes** | `.A`, `.Y`. |

### FastDos:fill_current_data

Reads the current sector into `FastDos:current_data` at `$ae00`, instead of reading `SPI_DATA` yourself.

```asm
    jsr FastDos:wait_for_data
    jsr FastDos:fill_current_data
```

| | |
| - | - |
| **Input** | `wait_for_data` has returned. |
| **Output** | The 512 bytes of the sector at `$ae00`. |
| **Changes** | `.A`, `.X`. |

It also reads the CRC bytes and deselects the card.

### FastDos:check_eof

Checks whether the whole file has been read.

```asm
    jsr FastDos:check_eof
    bcs end_of_file
```

| | |
| - | - |
| **Input** | None. |
| **Output** | Carry set: the read position is at or past the end of the file's cluster chain. |
| **Changes** | `.A`. |

This works in clusters, not bytes. `FastDos:file_size` has the file's size in bytes.

### FastDos:snap_current_position

Saves the read position, to go back to with `move_to_snap`.

| | |
| - | - |
| **Input** | None. |
| **Output** | None. |
| **Changes** | `.A`. |

### FastDos:move_to_snap

Goes back to the read position saved by `snap_current_position`.

| | |
| - | - |
| **Input** | None. |
| **Output** | None. |
| **Changes** | `.A`. |

Follow it with `open_current_sector` and `wait_for_data` to read from there.

### FastDos:open_current_sector

Asks the card for the current sector again.

| | |
| - | - |
| **Input** | None. |
| **Output** | None. |
| **Changes** | `.A`. |

## Example

Reading a file, a sector at a time:

```asm
    jsr FastDos:initialise          ; also sets RAM_BANK to Fastdos's bank

    ldx #<filename
    ldy #>filename
    jsr FastDos:open_file
    bcs not_found

.next_sector:
    jsr FastDos:wait_for_data

    ; read 512 bytes from SPI_DATA here

    lda SPI_DATA                    ; the 2 CRC bytes
    lda SPI_DATA

    jsr FastDos:read_next_sector
    ; ...

.filename:
    BM.Bytes(BM.StringToPetscii("DATA    BIN"));
```

[LibraryDev/Packer](../../LibraryDev/Packer) uses Fastdos to stream a bundle of LZ4 compressed files from the SD card.

## License

MIT. See the [LICENSE](../../LICENSE) file.
