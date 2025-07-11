; Fake license screen for FDS
; by TakuikaNinja

; The fake license screen sequence is ubiquitous with unlicensed FDS games, 
; so why can't us homebrew devs also have some fun here?
; Just plop this in as the NMI #3 vector at $dffa,
; ensuring the real NMI handler is also exposed to this code.
; If you don't have PRG-RAM to spare, this can be loaded into system RAM at $0200-$07ff instead.
; (I sure hope you're clearing system RAM during reset...)
; 
; The proper license screen bypass is already done by the time the fake one is displayed, 
; so feel free to skip the whole thing with a soft-reset.

; If you don't want the message at all (such as during development),
; Set the following flag to 0:
SHOW_MESSAGE = 1

Bypass:
		sei												; NMI already does this but mask IRQs anyway
		ldx #$00										; disable NMIs since we don't need them anymore
		stx $2000
		stx $4023
		lda #$83
		sta $4023										; reset disk registers
		lda #$2e
		sta $4025										; turn off drive motor
		dex
		txs												; S = $ff
		
		lda #<NonMaskableInterrupt						; put real NMI handler in NMI vector 3
		sta $dffa
		lda #>NonMaskableInterrupt
		sta $dffb
		
		lda #$35										; tell the FDS that the BIOS "did its job"
		sta $0102
		lda #$ac
		sta $0103
		
.if SHOW_MESSAGE = 1
		jsr FakeLicenseScreen
.endif
		
		jmp ($fffc)										; jump to reset FDS

.if SHOW_MESSAGE = 1
FakeLicenseScreen:
		jsr VINTWait
		jsr DisPFObj
		jsr VRAMStructWrite
	.addr FakeLicenseScreenPalettes
		jsr InitFakeLicenseScreens
		jsr VRAMStructWrite
	.addr FakeLicenseScreenTilemap

		lda #$20										; init timer
		sta $a2

ScrollLoop:
		jsr VINTWait
		jsr EnPF
		jsr SetScroll
		ldx $fc											; Y scroll
		inx
		inx
		cpx #$b0										; scroll until message is at the correct level
		bcs :+
		stx $fc		
:
		ldx #$80										; $80 = primary counter (9->0 loop)
		lda #$9f										; $81-$9f = always ticked (??->0)
		ldy #$bf										; $a0-$bf = ticked by primary "underflow" (??->0)
		jsr CounterLogic
		lda $a2
		bne ScrollLoop									; loop until timer expires
		rts

InitFakeLicenseScreens:
		lda #$20
		jsr InitFakeLicenseScreen
		lda #$28
		
InitFakeLicenseScreen:
		ldx #' '
		ldy #$00
		jmp VRAMFill

; VRAM transfer structures for fake license screen
FakeLicenseScreenPalettes:
	.dbyt $3f00
	encode_length INC1, COPY, 4
	.byte $0f, $00, $10, $20
	encode_terminator

; Bottom-left nametable tiles
FakeLicenseScreenTilemap:
	vram_addr $2800, 12, 0
	encode_string INC1, COPY, "HOMEBREW"
	vram_addr $2800, 7, 1
	encode_string INC1, COPY, "DISK CARD SOFTWARE"
	vram_addr $2800, 2, 3
	encode_string INC1, COPY, "THIS PRODUCT IS THE ORIGINAL"
	vram_addr $2800, 2, 4
	encode_string INC1, COPY, "WORK OF HOMEBREW DEVELOPERS"
	vram_addr $2800, 2, 5
	encode_string INC1, COPY, "AND IS NOT LICENSED BY THE"
	vram_addr $2800, 2, 6
	encode_string INC1, COPY, "MANUFACTURER OF THIS SYSTEM."
	encode_terminator
.endif

