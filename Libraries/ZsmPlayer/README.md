# ZSM Tiny and ZSM Tinier

ZSM Tiny and ZSM Tinier are ZSM playback routines optimised for size and speed. Both support PSG and YM. Tinier also plays PCM; Tiny does not, but it can skip over the extended commands (which is where ZSM puts PCM) so a track with PCM still plays its PSG and YM parts.

The timing of the playback is up to the caller. It is recommended that `tick` is called once a frame for 60 fps playback.

At the end of a track both players start again from the beginning. The ZSM loop point isn't used yet.

## Versions

There are two versions of the player, _Tiny_ and _Tinier_:
- `zsmtiny.bmasm`: plays a standard ZSM file, as it is.
- `zsmtinier.bmasm`: plays a custom 'compressed' version of the ZSM format, made by [ZSM Compress](#zsm-compress). This is the one that plays PCM.

The two playback routines are not compatible, but they are set up the same way.

## Examples

In this repository there are two test programs in the [library development folder](../../LibraryDev/ZsmPlayer), with a project file each:

- `tiny.json`: builds `src/tiny.bmasm` and boots `TINY.PRG`.
- `tinier.json`: builds `src/tinier.bmasm` and boots `TINIER.PRG`.

Both are in the folder's `launch.json`, so either can be picked from VS Code's Run and Debug list.

## Building the Player

The player is built for the tracks you want to play. It needs to know if the tracks use PSG, YM, extended commands or PCM. If a track has any of these features but the code isn't enabled, then the playback will crash. We do this to minimise the size of the playback code. Why test and handle for YM playback if the track is only PSG?!

```c#
import ZsmPlayer="Libraries/ZsmPlayer/zsmtiny.bmasm";      // or zsmtinier.bmasm

ZsmPlayer.Create().WithPsg().WithYm().UseZp().UseRamBank(2).Build();
```

| Option | Player | Description |
| ------ | ------ | ----------- |
| `WithPsg()` | Both | Play PSG writes. |
| `WithYm()` | Both | Play YM writes. |
| `WithExtCommands()` | Tiny | Skip over the extended commands, including PCM. |
| `WithPcm()` | Tinier | Play PCM. Needs `UseZp()`. |
| `UseZp()` | Both | Keep the player's pointers in the ZP, making the code smaller and faster. 2 bytes for Tiny, 4 for Tinier and 8 for Tinier with PCM. |
| `UseRamBank(bank)` | Both | The RAM bank the track is loaded into, built into the code to save a few cycles. Without it, the RAM bank when `init_player` is called is used. |

The `Create()...Build()` call can go anywhere in your main file. If you don't call it, the player is built for PSG and YM tracks.

The player's code goes after your main file's code, unless you place it yourself, eg to put it in a particular segment:

```
place ZsmPlayer.code
```

`ZsmPlayer.Generate();` still works, and does the same thing.

## Reference

The code is in the *ZsmPlayer* scope.

### ZsmPlayer:init_player

Sets the player to the start of the track. Call it once the track is loaded, before the first `tick`, and again to restart the track.

```asm
    lda #2              ; the track's RAM bank, if UseRamBank wasn't set
    sta RAM_BANK
    jsr ZsmPlayer:init_player
```

| | |
| - | - |
| **Input** | `RAM_BANK`: the bank the track starts in, if `UseRamBank` wasn't set. |
| **Output** | None. |
| **Changes** | `.A`. |

The track must start at `$a000` in its bank: a ZSM file for Tiny, or the output of [ZSM Compress](#zsm-compress) for Tinier.

### ZsmPlayer:tick

Plays the next line of the track. Call it once a frame, eg after waiting for VSYNC, for 60 fps playback.

```asm
.loop:
    wai                 ; wait for the VSYNC interrupt
    jsr ZsmPlayer:tick
    bra loop
```

| | |
| - | - |
| **Input** | None. |
| **Output** | None. |
| **Changes** | `.A`, `.X`, `.Y`, `RAM_BANK`.<br>With PCM: VERA's `AUDIO_CTRL`, `AUDIO_RATE` and the PCM FIFO. |

PSG writes go through VERA's data port 0. `ADDR0` is saved and put back, but `ADDRSEL` must be 0 when it's called.

YM writes wait for the YM to be ready, so a tick with a lot of YM writes takes longer.

With PCM, `tick` also feeds VERA's PCM FIFO, so it needs to be called every frame for the sound not to break up.

At the end of the track it starts again from the beginning.

## ZSM Compress

Tinier uses a special form of ZSM file. It's a 'compressed' format where each line within the playback is de-duplicated, followed by a list of lines in the order they're played.

### Compression

There are two ways to compress the file. Either directly in your `bmasm` file:

```c#
var zsmCompFile = ZsmCompressor.Compress(File.ReadAllBytes(@"../AUDIO.ZSM"), zsmRamBank, 0xa000,
    out var dictionarySize, out var dataSize, out var pcmSize, out var instrumentCode);
File.WriteAllBytes(@"../AUDCOMP.BIN", zsmCompFile);
```

Or via the command line application in the [Apps/ZsmCompress](../../Apps/ZsmCompress) folder.

For a track with PCM, `instrumentCode` holds the code that plays each instrument. It has to be placed in the *ZsmPlayer* scope, after the player:

```
place ZsmTinier.code

.scope ZsmPlayer
@(instrumentCode)
.endscope
```

The command line application doesn't produce this code, so PCM tracks need to be compressed in the `bmasm` file.

The file generated is not a general-purpose file, as the address of each line is stored within. This is to improve performance, as the location of where the player needs to look is built into the data stream. It is vital that the address and bank passed into the compressor are the same as the ZsmPlayer that is built.

## Code

In its smallest form, that only handles PSG and uses the ZP, the compressed playback code is 163 bytes. The standard player is only 126 bytes.

### Size vs Options

Player and the player size change in bytes per option. The base size is just with PSG and RAM bank not specified.

| Version | Size | ZP | RamBank | YM | Ext | Min Size | Max Size |
| ------- | ---- | -- | ------- | -- | --- | -------- | -------- |
| Tinier | 198 bytes | -18 | -17 | +30 | +34 | 163 bytes | 262 bytes |
| Tiny | 143 bytes | 0 | -17 | +30 | +34 | 126 bytes | 241 bytes |

The way the code is built is to optimise for the smallest code size by ensuring we do not include features that are not needed. This is why the library is only available as code, not as an object file or other means of sharing the binary.

### Example

The code generated for a player that supports PSG only, RAM bank 2 and makes use of 4 bytes in the ZP to minimise size is as below.

The generated code can always be viewed by setting `saveGeneratedBmasm` to true in the project file.

``` asm
.segment ZP, scope:ZsmPlayer
.padvar ushort data_pointer
.padvar ushort line_pointer
.endsegment

.scope ZsmPlayer
.constvar uint psg_start = 0x1f9c0

.proc get_byte
    inc data_pointer
    bne +skip
    inc data_pointer + 1
    lda data_pointer + 1
    cmp #$c0
    bne +skip
    inc RAM_BANK
    lda #$a0
    sta data_pointer + 1
    stz data_pointer

.skip:
    lda (data_pointer)
    rts
.endproc

.proc get_line_byte
    inc line_pointer
    bne +skip
    inc line_pointer + 1
    lda line_pointer + 1
    cmp #$c0
    bne +skip
    inc RAM_BANK
    lda #$a0
    sta line_pointer + 1
    stz line_pointer

.skip:
    lda (line_pointer)
    rts
.endproc

.proc tick
    lda countdown: #$00
    beq tick_setup
    dec countdown
    rts

.tick_setup:
    lda line_bank: #$ab
    sta RAM_BANK
    jsr get_line_byte
    sta data_pointer
    jsr get_line_byte
    sta data_pointer + 1
    jsr get_line_byte
    ldx RAM_BANK
    stx line_bank
    sta RAM_BANK
    ldy ADDRx_H
    sty addr_h
    ldy ADDRx_M
    sty addr_m
    ldy ADDRx_L
    sty addr_l
    ldy #^psg_start
    sty ADDRx_H
    ldy #>psg_start
    sty ADDRx_M

.tick_loop:
    jsr get_byte
    bmi exit

.vera:
    clc
    adc #<psg_start
    sta ADDRx_L
    jsr get_byte
    sta DATA0
    bra -tick_loop

.ext_or_ym:

.exit:
    ldy addr_h: #$ab
    sty ADDRx_H
    ldy addr_m: #$ab
    sty ADDRx_M
    ldy addr_l: #$ab
    sty ADDRx_L
    and #$7f
    beq all_done
    dec
    sta countdown

.step_done:
    rts

.all_done:
.endproc

.proc init_player
    lda #2
    sta tick:line_bank
    lda #<$a000-1
    sta line_pointer
    lda #>$a000-1
    sta line_pointer + 1
    rts
.endproc

.endscope
```

## License

The playback code is licensed under the MIT License. See the [LICENSE](../../LICENSE) file for more info.
