RedsHouse1F_Script: ; edited
	RPTextChooser RedsHouse1F_TextPointers, RedsHouse1F_TextPointers_Rocket
	call EnableAutoTextBoxDrawing
	ld hl, RedsHouse1F_ScriptPointers
	ld a, [wCurMapScript] ; edited
	call CallFunctionInTable
	ret

RedsHouse1F_ScriptPointers: ; new
	dw RedsHouse1FScript0

RedsHouse1FScript0: ; edited, made trivial
	ret

RedsHouse1F_TextPointers:
	dw RedsHouse1FMomText
	dw RedsHouse1FDadText ; new
	; signs
	dw RedsHouse1FTVText
	dw RedsHouse1FPictureText ; new

RedsHouse1F_TextPointers_Rocket:
	dw RedsHouse1FMomText_RP
	dw RedsHouse1FDadText ; unused
	; signs
	dw RedsHouse1FTVText_RP
	dw RedsHouse1FPictureText_RP

RedsHouse1FMomText:
	text_asm
	callfar Func_f1b73
	jp TextScriptEnd

RedsHouse1FDadText:
	text_far _RedsHouse1FDadText
	text_end

RedsHouse1FTVText:
	text_asm
	callfar Func_f1bc4
	jp TextScriptEnd

RedsHouse1FPictureText: ; new
	text_asm
	ld hl, RedsHouse1FPictureText_AfterMissingno
	CheckEvent EVENT_DEFEATED_MISSINGNO
	jr nz, .printAndEnd
	ld hl, RedsHouse1FPictureText_BeforeMissingno
.printAndEnd
	call PrintText
	jp TextScriptEnd

RedsHouse1FPictureText_BeforeMissingno: ; new
	text_far _RedsHouse1FPictureText_BeforeMissingno
	text_end

RedsHouse1FPictureText_AfterMissingno: ; new
	text_far _RedsHouse1FPictureText_AfterMissingno
	text_end

; new for RP =========================

RedsHouse1FMomText_RP:
	text_asm
	call StopAllMusic
	ld hl, RedsHouse1FMomText_RP_Core
	call PrintText
	jp TextScriptEnd

RedsHouse1FMomText_RP_Core:
	text_far _RedsHouse1FMomText_RP_Core
	text_end

RedsHouse1FTVText_RP:
	text_asm
	ld hl, RedsHouse1FTVText_RP_Side
	ld a, [wSpritePlayerStateData1FacingDirection]
	cp SPRITE_FACING_UP
	jp nz, .got_text
	ld hl, RedsHouse1FTVText_RP_Front
.got_text
	call PrintText
	jp TextScriptEnd

RedsHouse1FTVText_RP_Side:
	text_far _RedsHouse1FTVText_RP_Side
	text_end

RedsHouse1FTVText_RP_Front:
	text_far _RedsHouse1FTVText_RP_Front
	text_end

RedsHouse1FPictureText_RP:
	text_asm
	CheckEvent EVENT_RP_RIPPED_DADS_PHOTO
	ld hl, RedsHouse1FPictureText_RP_Post
	jr nz, .printAndEnd
	SetEvent EVENT_RP_RIPPED_DADS_PHOTO
	ld hl, RedsHouse1FPictureText_RP_Pre
.printAndEnd
	call PrintText
	jp TextScriptEnd

RedsHouse1FPictureText_RP_Post:
	text_far _RedsHouse1FPictureText_RP_Post
	text_end

RedsHouse1FPictureText_RP_Pre:
	text_far _RedsHouse1FPictureText_RP_Pre
	text_end
