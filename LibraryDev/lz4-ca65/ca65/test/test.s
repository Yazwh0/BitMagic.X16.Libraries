; Tests the Lz4 library exported from BitMagic: decompresses some known data, compares it with the original,
; and prints LZ4 PASS or LZ4 FAIL.
;
; cl65 -t cx16 -C cx16-asm.cfg -u __EXEHDR__ -o LZ4TEST.PRG test.s ../lz4.o

.setcpu "65C02"

.import lz4_init, lz4_to_ram, lz4_decompress

CHROUT = $FFD2
r0     = $02                ; the kernal's r0, where lz4_init takes the compressed data's address
OUTPUT = $6000              ; where the data is decompressed to

.segment "ZEROPAGE"
out_ptr:    .res 2
exp_ptr:    .res 2
count:      .res 2

.segment "CODE"
main:
    ; the compressed data and its length
    lda #<compressed
    sta r0
    lda #>compressed
    sta r0 + 1
    ldx #<COMPRESSED_LENGTH
    ldy #>COMPRESSED_LENGTH
    jsr lz4_init

    ; where it goes
    ldx #<OUTPUT
    ldy #>OUTPUT
    jsr lz4_to_ram

    ; a batch of compressed bytes at a time, until it's all done
@more:
    clc
    jsr lz4_decompress
    bcc @more

    ; compare the output with the original
    lda #<OUTPUT
    sta out_ptr
    lda #>OUTPUT
    sta out_ptr + 1
    lda #<original
    sta exp_ptr
    lda #>original
    sta exp_ptr + 1
    lda #<ORIGINAL_LENGTH
    sta count
    lda #>ORIGINAL_LENGTH
    sta count + 1

@compare:
    lda count
    ora count + 1
    beq @pass

    lda (out_ptr)
    cmp (exp_ptr)
    bne @fail

    inc out_ptr
    bne :+
    inc out_ptr + 1
:   inc exp_ptr
    bne :+
    inc exp_ptr + 1
:   lda count
    bne :+
    dec count + 1
:   dec count
    bra @compare

@pass:
    ldx #0
:   lda pass_text, x
    beq @done
    jsr CHROUT
    inx
    bra :-

@fail:
    ldx #0
:   lda fail_text, x
    beq @done
    jsr CHROUT
    inx
    bra :-

@done:
    rts

.segment "RODATA"
pass_text:  .byte "lz4 pass", 13, 0       ; lower case: the cx16 target's character map shows it as capitals
fail_text:  .byte "lz4 fail", 13, 0

.include "testdata.inc"
