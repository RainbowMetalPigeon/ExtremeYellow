; Syntactic sugar macros

MACRO lb ; r, hi, lo
	ld \1, ((\2) & $ff) << 8 + ((\3) & $ff)
ENDM

MACRO ldpal
	ld \1, \2 << 6 | \3 << 4 | \4 << 2 | \5
ENDM

; Design patterns

MACRO dict
	IF \1 == 0
		and a
	ELSE
		cp \1
	ENDC
	jp z, \2
ENDM

; new =====================================

MACRO switch_sram_bank
; assumes that the requested bank (0-3) is in register a
	push bc
	ld b, a
	ld a, [wCurrentSaveSlot] ; 0, 1, 2, or 3
	add a ; double
	add a ; quadruple the slot, because we have 4 banks per save slot
	add b ; add the requested bank
	ld [MBC1SRamBank], a ; write to hardware register $4000
	pop bc
ENDM

MACRO RPTextChooser
	CheckEvent EVENT_ROCKET_PATH
	ld hl, \2
	jr nz, .pointersFound
	ld hl, \1
.pointersFound
	ld a, l
	ld [wMapTextPtr], a
	ld a, h
	ld [wMapTextPtr+1], a
ENDM

; \1 = text label; expects _\1_Before and _\1_After in the text files
MACRO VillaOwnerText
\1:
	text_asm
	CheckEvent EVENT_FOUND_VIRIDIAN_VILLA_OWNER
	ld hl, \1_Before
	jr z, .print
	ld hl, \1_After
.print
	call PrintText
	jp TextScriptEnd
\1_Before:
	text_far _\1_Before
	text_end
\1_After:
	text_far _\1_After
	text_end
ENDM
