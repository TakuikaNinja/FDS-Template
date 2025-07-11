.include "defs.asm"
.include "ram.asm"
.include "constants.asm"
.include "macros.asm"

; If additional disk I/O is needed (including disk copier support),
; the file amount block needs to be correct. Set the following flag to 1 if this is the case:
USE_FINAL_FILE = 1

BOOT_ID = 4
FILE_COUNT = BOOT_ID + 1 + 1

.segment "SIDE1A"
; block 1
.byte $01
.byte "*NINTENDO-HVC*"
.byte $00 ; manufacturer
.byte "TEM" ; game ID
.byte $20 ; normal disk
.byte $00 ; game version
.byte $00 ; side
.byte $00 ; disk
.byte $00 ; disk type
.byte $00 ; unknown
.byte BOOT_ID ; boot file ID
.byte $FF,$FF,$FF,$FF,$FF
.byte $35 ; year (heisei era)
.byte $07 ; month
.byte $03 ; day
.byte $49 ; country
.byte $61, $00, $00, $02, $00, $00, $00, $00, $00 ; unknown
.byte $35 ; year (heisei era)
.byte $07 ; month
.byte $03 ; day
.byte $00, $80 ; unknown
.byte $00, $00 ; disk writer serial number
.byte $07 ; unknown
.byte $00 ; disk write count
.byte $00 ; actual disk side
.byte $00 ; disk type?
.byte $00 ; disk version?
; block 2
.byte $02
.byte FILE_COUNT

.segment "FILE0_HDR"
; block 3
.import __FILE0_DAT_RUN__
.import __FILE0_DAT_SIZE__
.byte $03
.byte 0,0
.byte "PROGRAM-"
.word __FILE0_DAT_RUN__
.word __FILE0_DAT_SIZE__
.byte 0 ; PRG
; block 4
.byte $04
.segment "FILE0_DAT"
.include "main.asm"

.segment "FILE1_HDR"
; block 3
.import __FILE1_DAT_RUN__
.import __FILE1_DAT_SIZE__
.byte $03
.byte 1,1
.byte "VECTORS-"
.word __FILE1_DAT_RUN__
.word __FILE1_DAT_SIZE__
.byte 0 ; PRG
; block 4
.byte $04
; FDS vectors
.segment "FILE1_DAT"
.word NonMaskableInterrupt
.word NonMaskableInterrupt
.word Bypass ; default, used for license screen bypass
.word Reset
.word InterruptRequest

.segment "FILE2_HDR"
; block 3
.import __FILE2_DAT_SIZE__
.import __FILE2_DAT_RUN__
.byte $03
.byte 2,2
.byte "CHARS---"
.word __FILE2_DAT_RUN__
.word __FILE2_DAT_SIZE__
.byte 1 ; CHR
; block 4
.byte $04
.segment "FILE2_DAT"
.incbin "Jroatch-chr-sheet.chr"
.incbin "Jroatch-chr-sheet.chr"

; Fake license screen
.segment "FILE3_HDR"
; block 3
.import __FILE3_DAT_SIZE__
.import __FILE3_DAT_RUN__
.byte $03
.byte 3,3
.byte "-BYPASS-"
.word __FILE3_DAT_RUN__
.word __FILE3_DAT_SIZE__
.byte 0 ; PRG
; block 4
.byte $04
.segment "FILE3_DAT"
.include "fake_license_screen.asm"

; This block is the last to load, and enables NMI by "loading" the NMI enable value
; directly into the PPU control register at PPU_CTRL.
; While the disk loader continues searching for one more boot file,
; eventually an NMI fires, allowing us to take control of the CPU before the
; license screen is displayed.
.segment "FILE4_HDR"
; block 3
.import __FILE4_DAT_SIZE__
.import __FILE4_DAT_RUN__
.byte $03
.byte 4,4
.byte "-BYPASS-"
.word __FILE4_DAT_RUN__
.word __FILE4_DAT_SIZE__
.byte 0 ; PRG
; block 4
.byte $04
.segment "FILE4_DAT"
.byte $80 ; enable NMI byte sent to PPU_CTRL

.if USE_FINAL_FILE = 1
; This block will never be loaded but it is large enough for an NMI to trigger
; while seeking the disk on boot-up. 
.segment "FILE5_HDR"
; block 3
.import __FILE5_DAT_SIZE__
.import __FILE5_DAT_RUN__
.byte $03
.byte 5,$FF
.byte "-BYPASS-"
.word __FILE5_DAT_RUN__
.word __FILE5_DAT_SIZE__
.byte 0 ; PRG
; block 4
.byte $04
.segment "FILE5_DAT"
.res $0400, $00
.endif

