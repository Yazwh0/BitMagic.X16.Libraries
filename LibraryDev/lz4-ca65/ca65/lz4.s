; Made by BitMagic.Ca65Export from main.generated.bmasm. Rebuild rather than edit.
.setcpu "65C02"
.dbg file, "c:/Documents/Source/BitMagic.X16.Libraries/LibraryDev/lz4-ca65/src/main.bmasm", 951, 1798285942
.dbg file, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 12553, 1797679339

.export lz4_init
.export lz4_to_ram
.export lz4_decompress

.segment "ZEROPAGE"
__bm_ZP:
    .res 6

.segment "BSS"
__bm_Bss:
    .res 10

.segment "CODE"
__bm_Code:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/LibraryDev/lz4-ca65/src/main.bmasm", 14
    jsr a:__bm_Code + $003B                 ; jsr Lz4:decompress_init
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/LibraryDev/lz4-ca65/src/main.bmasm", 15
    lda z:$02                               ; lda KERNAL:r0L
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/LibraryDev/lz4-ca65/src/main.bmasm", 16
    sta a:__bm_Code + $015F                 ; sta Lz4:getbyte:read_pos
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/LibraryDev/lz4-ca65/src/main.bmasm", 17
    lda z:$03                               ; lda KERNAL:r0H
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/LibraryDev/lz4-ca65/src/main.bmasm", 18
    sta a:__bm_Code + $0160                 ; sta Lz4:getbyte:read_pos + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/LibraryDev/lz4-ca65/src/main.bmasm", 19
    rts                                     ; rts
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 529
    lda #$20                                ; lda #$20 ; JSR
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 530
    sta a:__bm_Code + $0143                 ; sta Lz4:write_litteral:dest_call
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 531
    lda #<(__bm_Code + $01F4)               ; lda #<Lz4:writebyte_ram
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 532
    sta a:__bm_Code + $0144                 ; sta Lz4:write_litteral:dest_call + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 533
    lda #>(__bm_Code + $01F4)               ; lda #>Lz4:writebyte_ram
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 534
    sta a:__bm_Code + $0145                 ; sta Lz4:write_litteral:dest_call + 2
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 536
    lda #<(__bm_Code + $01C5)               ; lda #<Lz4:write_copy_ram
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 537
    sta a:__bm_Code + $00B2                 ; sta Lz4:decompress:write_proc
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 538
    lda #>(__bm_Code + $01C5)               ; lda #>Lz4:write_copy_ram
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 539
    sta a:__bm_Code + $00B3                 ; sta Lz4:decompress:write_proc + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 548
    lda #$00                                ; lda #<0
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 549
    sta a:__bm_Code + $01F5                 ; sta Lz4:writebyte_ram:write_pos
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 550
    lda #$00                                ; lda #>0
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 551
    sta a:__bm_Code + $01F6                 ; sta Lz4:writebyte_ram:write_pos + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/LibraryDev/lz4-ca65/src/main.bmasm", 25
    stx a:__bm_Code + $01F5                 ; stx Lz4:writebyte_ram:write_pos
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/LibraryDev/lz4-ca65/src/main.bmasm", 26
    sty a:__bm_Code + $01F6                 ; sty Lz4:writebyte_ram:write_pos + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/LibraryDev/lz4-ca65/src/main.bmasm", 27
    rts                                     ; rts
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/LibraryDev/lz4-ca65/src/main.bmasm", 32
    jmp a:__bm_Code + $004F                 ; jmp Lz4:decompress
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 39
    stx a:__bm_Bss + $0005                  ; stx source_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 40
    sty a:__bm_Bss + $0006                  ; sty source_length + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 45
    lda #<(__bm_Code)                       ; lda #<Main:lz4_init
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 46
    sta a:__bm_Code + $015F                 ; sta getbyte:read_pos
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 47
    lda #>(__bm_Code)                       ; lda #>Main:lz4_init
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 48
    sta a:__bm_Code + $0160                 ; sta getbyte:read_pos + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 51
    stz a:__bm_Bss                          ; stz decompress_state
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 53
    rts                                     ; rts
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 61
    bcs L2059                               ; bcs +skip_initialise_byte_count
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 62
    lda #$00                                ; lda #0
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 63
    sta z:__bm_ZP + $0002                   ; sta batch_byte_count
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 64
    lda #$02                                ; lda #2
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 65
    sta z:__bm_ZP + $0003                   ; sta batch_byte_count + 1
L2059:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 67
    lda #$00                                ; lda #0
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 68
    sta a:__bm_Bss + $0003                  ; sta requested_byte_count
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 69
    lda #$02                                ; lda #2
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 70
    sta a:__bm_Bss + $0004                  ; sta requested_byte_count + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 84
    stz a:__bm_Bss + $0009                  ; stz all_done			; clear the all done flag
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 85
    lda z:__bm_ZP + $0003                   ; lda batch_byte_count + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 86
    cmp a:__bm_Bss + $0006                  ; cmp source_length + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 87
    bcc L2087                               ; bcc set_this_length		; carry is set if source_length is higher
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 88
    bne L2078                               ; bne replace				; not equal, so source_length is lower, other wise check lower byte
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 90
    lda z:__bm_ZP + $0002                   ; lda batch_byte_count
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 91
    cmp a:__bm_Bss + $0005                  ; cmp source_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 92
    bcc L2087                               ; bcc set_this_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 93
    beq L2087                               ; beq set_this_length
L2078:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 96
    lda a:__bm_Bss + $0005                  ; lda source_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 97
    sta z:__bm_ZP + $0002                   ; sta batch_byte_count
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 98
    lda a:__bm_Bss + $0006                  ; lda source_length + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 99
    sta z:__bm_ZP + $0003                   ; sta batch_byte_count + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 100
    lda #$01                                ; lda #1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 101
    sta a:__bm_Bss + $0009                  ; sta all_done			; indicate this is the last batch
L2087:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 105
    clc                                     ; clc
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 106
    lda z:__bm_ZP + $0002                   ; lda batch_byte_count
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 107
    sta a:__bm_Bss + $0007                  ; sta this_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 108
    adc #$01                                ; adc #1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 109
    sta z:__bm_ZP + $0002                   ; sta batch_byte_count
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 110
    lda z:__bm_ZP + $0003                   ; lda batch_byte_count + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 111
    sta a:__bm_Bss + $0008                  ; sta this_length + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 112
    adc #$00                                ; adc #0
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 113
    sta z:__bm_ZP + $0003                   ; sta batch_byte_count + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 115
    lda z:__bm_ZP + $0002                   ; lda batch_byte_count
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 116
    beq L20A0                               ; beq +
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 117
    inc z:__bm_ZP + $0003                   ; inc batch_byte_count + 1
L20A0:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 121
    ldx a:__bm_Bss                          ; ldx decompress_state
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 122
    jmp (__bm_Code + $00A6, x)              ; jmp (state_jumptable, x)
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 125
    .word __bm_Code + $00E9                 ; .word get_length_init
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 126
    .word __bm_Code + $0120                 ; .word get_litteral_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 127
    .word __bm_Code + $0140                 ; .word write_litteral
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 128
    .word __bm_Code + $0190                 ; .word get_lookback_l
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 129
    .word __bm_Code + $019B                 ; .word get_lookback_h
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 130
    .word __bm_Code + $016F                 ; .word get_copy_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 135
    .word __bm_Code + $01C5                 ; .word write_copy_ram
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 145
    lda a:__bm_Bss + $0005                  ; lda source_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 146
    sec                                     ; sec
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 147
    sbc a:__bm_Bss + $0007                  ; sbc this_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 148
    sta a:__bm_Bss + $0005                  ; sta source_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 149
    lda a:__bm_Bss + $0006                  ; lda source_length + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 150
    sbc a:__bm_Bss + $0008                  ; sbc this_length + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 151
    sta a:__bm_Bss + $0006                  ; sta source_length + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 153
    lda a:__bm_Bss + $0009                  ; lda all_done
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 154
    bne L20D6                               ; bne decompress_done
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 157
    lda z:__bm_ZP + $0002                   ; lda batch_byte_count
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 158
    ora z:__bm_ZP + $0003                   ; ora batch_byte_count + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 159
    beq L20D4                               ; beq +
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 160
    dec z:__bm_ZP + $0003                   ; dec batch_byte_count + 1
L20D4:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 163
    clc                                     ; clc								; indicate we're not done, just ran out of the requested bytes
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 164
    rts                                     ; rts
L20D6:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 170
    sec                                     ; sec
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 171
    lda a:__bm_Bss + $0003                  ; lda requested_byte_count
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 172
    sbc a:__bm_Bss + $0007                  ; sbc this_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 173
    sta z:__bm_ZP + $0002                   ; sta batch_byte_count
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 174
    lda a:__bm_Bss + $0004                  ; lda requested_byte_count + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 175
    sbc a:__bm_Bss + $0008                  ; sbc this_length + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 176
    sta z:__bm_ZP + $0003                   ; sta batch_byte_count + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 178
    sec                                     ; sec								; indicate we're done
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 179
    rts                                     ; rts
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 191
    stz z:__bm_ZP + $0001                   ; stz copy_length + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 192
    stz z:__bm_ZP + $0005                   ; stz block_length + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 194
    jsr a:__bm_Code + $0156                 ; jsr getbyte
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 197
    tax                                     ; tax
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 198
    clc                                     ; clc
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 199
    and #$0F                                ; and #$f
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 200
    adc #$04                                ; adc #4
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 201
    sta z:__bm_ZP                           ; sta copy_length					; gets completed after the literal block
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 203
    txa                                     ; txa
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 204
    lsr a                                   ; lsr
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 205
    lsr a                                   ; lsr
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 206
    lsr a                                   ; lsr
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 207
    lsr a                                   ; lsr
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 208
    beq L2113                               ; beq no_litteral
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 209
    sta z:__bm_ZP + $0004                   ; sta block_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 210
    cmp #$0F                                ; cmp #$0f
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 211
    beq L211B                               ; beq more_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 213
    cmp #$00                                ; cmp #0							; .A is block_length from above
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 214
    beq L210B                               ; beq +
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 215
    inc z:__bm_ZP + $0005                   ; inc block_length + 1
L210B:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 218
    ldx #$04                                ; ldx #WRITE_LITTERAL				; write litteral to output
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 219
    stx a:__bm_Bss                          ; stx decompress_state
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 220
    jmp a:__bm_Code + $0140                 ; jmp write_litteral
L2113:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 223
    lda #$06                                ; lda #GET_LOOKBACK_L
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 224
    sta a:__bm_Bss                          ; sta decompress_state			; we have the copy offset already
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 225
    jmp a:__bm_Code + $0190                 ; jmp get_lookback_l
L211B:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 228
    ldx #$02                                ; ldx #GET_LITTERAL_LENGTH		; keep reading length data
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 229
    stx a:__bm_Bss                          ; stx decompress_state
L2120:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 237
    jsr a:__bm_Code + $0156                 ; jsr getbyte
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 238
    beq L2133                               ; beq done
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 240
    tax                                     ; tax								; keep so we can check if its not $ff
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 241
    clc                                     ; clc
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 242
    adc z:__bm_ZP + $0004                   ; adc block_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 243
    sta z:__bm_ZP + $0004                   ; sta block_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 244
    bcc L212F                               ; bcc add_skip
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 245
    inc z:__bm_ZP + $0005                   ; inc block_length + 1
L212F:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 248
    cpx #$FF                                ; cpx #$ff
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 249
    beq L2120                               ; beq -loop
L2133:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 253
    lda z:__bm_ZP + $0004                   ; lda block_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 254
    cmp #$00                                ; cmp #0
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 255
    beq L213B                               ; beq +
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 256
    inc z:__bm_ZP + $0005                   ; inc block_length + 1
L213B:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 259
    ldx #$04                                ; ldx #WRITE_LITTERAL
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 260
    stx a:__bm_Bss                          ; stx decompress_state
L2140:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 267
    jsr a:__bm_Code + $0156                 ; jsr getbyte
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 269
    jsr a:$ABCD                             ; jsr $abcd
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 271
    dec z:__bm_ZP + $0004                   ; dec block_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 272
    bne L2140                               ; bne -loop
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 273
    dec z:__bm_ZP + $0005                   ; dec block_length + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 274
    bne L2140                               ; bne -loop
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 277
    lda #$06                                ; lda #GET_LOOKBACK_L
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 278
    sta a:__bm_Bss                          ; sta decompress_state			; we have the copy offset already
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 279
    jmp a:__bm_Code + $0190                 ; jmp get_lookback_l
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 286
    dec z:__bm_ZP + $0002                   ; dec batch_byte_count
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 287
    bne L215E                               ; bne +
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 288
    dec z:__bm_ZP + $0003                   ; dec batch_byte_count + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 289
    beq L216A                               ; beq this_batch_done
L215E:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 299
    lda a:$ABCD                             ; lda read_pos: $abcd
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 300
    inc a:__bm_Code + $015F                 ; inc read_pos
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 301
    bne L2169                               ; bne exit
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 302
    inc a:__bm_Code + $0160                 ; inc read_pos + 1
L2169:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 305
    rts                                     ; rts
L216A:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 309
    pla                                     ; pla
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 310
    pla                                     ; pla
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 311
    jmp a:__bm_Code + $00B4                 ; jmp decompress:decompress_exit
L216F:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 317
    jsr a:__bm_Code + $0156                 ; jsr getbyte
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 318
    beq L2182                               ; beq done
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 320
    tax                                     ; tax								; keep so we can check if its not $ff
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 321
    clc                                     ; clc
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 322
    adc z:__bm_ZP                           ; adc copy_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 323
    sta z:__bm_ZP                           ; sta copy_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 324
    bcc L217E                               ; bcc +
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 325
    inc z:__bm_ZP + $0001                   ; inc copy_length + 1
L217E:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 326
    cpx #$FF                                ; .:	cpx #$ff
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 327
    beq L216F                               ; beq -loop
L2182:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 331
    lda z:__bm_ZP                           ; lda copy_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 332
    beq L2188                               ; beq +
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 333
    inc z:__bm_ZP + $0001                   ; inc copy_length	+ 1
L2188:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 336
    ldx #$0C                                ; ldx #WRITE_COPY					; copy litteral
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 337
    stx a:__bm_Bss                          ; stx decompress_state
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 338
    jmp (__bm_Code + $00B2)                 ; jmp (decompress:write_proc)
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 343
    jsr a:__bm_Code + $0156                 ; jsr getbyte
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 344
    sta a:__bm_Bss + $0001                  ; sta copy_lookback
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 346
    ldx #$08                                ; ldx #GET_LOOKBACK_H				; get high byte of lookback
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 347
    stx a:__bm_Bss                          ; stx decompress_state
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 352
    jsr a:__bm_Code + $0156                 ; jsr getbyte
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 353
    sta a:__bm_Bss + $0002                  ; sta copy_lookback + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 355
    lda z:__bm_ZP                           ; lda copy_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 356
    beq L21BF                               ; beq no_copy
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 357
    cmp #$13                                ; cmp #MORE_LITTERAL_LENGTH
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 358
    beq L21B7                               ; beq next_copy_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 361
    lda z:__bm_ZP                           ; lda copy_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 362
    beq L21AF                               ; beq +
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 363
    inc z:__bm_ZP + $0001                   ; inc copy_length	+ 1
L21AF:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 366
    ldx #$0C                                ; ldx #WRITE_COPY					; write copy
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 367
    stx a:__bm_Bss                          ; stx decompress_state
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 368
    jmp (__bm_Code + $00B2)                 ; jmp (decompress:write_proc)
L21B7:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 371
    lda #$0A                                ; lda #GET_COPY_LENGTH
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 372
    sta a:__bm_Bss                          ; sta decompress_state			; read the length of the copy
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 373
    jmp a:__bm_Code + $016F                 ; jmp get_copy_length
L21BF:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 376
    stz a:__bm_Bss                          ; stz decompress_state			; read the length of the copy
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 377
    jmp a:__bm_Code + $00A0                 ; jmp decompress:done
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 385
    sec                                     ; sec
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 386
    lda a:__bm_Code + $01F5                 ; lda writebyte_ram:write_pos
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 387
    sbc a:__bm_Bss + $0001                  ; sbc copy_lookback
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 388
    sta a:__bm_Code + $01D9                 ; sta lookback
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 390
    lda a:__bm_Code + $01F6                 ; lda writebyte_ram:write_pos + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 391
    sbc a:__bm_Bss + $0002                  ; sbc copy_lookback + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 392
    sta a:__bm_Code + $01DA                 ; sta lookback + 1
L21D8:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 395
    lda a:$ABCD                             ; lda lookback: $abcd
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 396
    jsr a:__bm_Code + $01F4                 ; jsr writebyte_ram
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 398
    inc a:__bm_Code + $01D9                 ; inc lookback
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 399
    bne L21E6                               ; bne skip
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 400
    inc a:__bm_Code + $01DA                 ; inc lookback + 1
L21E6:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 403
    dec z:__bm_ZP                           ; dec copy_length
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 404
    bne L21D8                               ; bne -loop
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 405
    dec z:__bm_ZP + $0001                   ; dec copy_length + 1
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 406
    bne L21D8                               ; bne -loop
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 408
    stz a:__bm_Bss                          ; stz decompress_state
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 409
    jmp a:__bm_Code + $00E9                 ; jmp get_length_init
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 415
    sta a:$ABCD                             ; sta write_pos: $abcd
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 416
    inc a:__bm_Code + $01F5                 ; inc write_pos
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 417
    bne L21FF                               ; bne exit
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 418
    inc a:__bm_Code + $01F6                 ; inc write_pos + 1
L21FF:
    .dbg line, "c:/Documents/Source/BitMagic.X16.Libraries/Libraries/Lz4/lz4.bmasm", 420
    rts                                     ; rts

; the exports, as places in the segments above
lz4_init := __bm_Code
lz4_to_ram := __bm_Code + $000E
lz4_decompress := __bm_Code + $0038
