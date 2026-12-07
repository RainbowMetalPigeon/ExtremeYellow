ViridianNicknameHouse_Script: ; edited
	RPTextChooser ViridianNicknameHouse_TextPointers, ViridianNicknameHouse_TextPointers_Rocket
	call SpawnRival2Route22 ; new
	ld a, TRUE
	ld [wAutoTextBoxDrawingControl], a
	dec a
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	call EnableAutoTextBoxDrawing
	ret

SpawnRival2Route22:
    ld hl, wCurrentMapScriptFlags
    bit 5, [hl]
    res 5, [hl]
    ret z
	CheckEvent EVENT_2ND_ROUTE22_RIVAL_BATTLE_BEATEN
	ret nz ; do nothing if we already beaten the 2nd R22 rival
	callfar CountHowManyBadges ; d=#badges
	ld a, d
	cp 8
	ret nz ; do nothing if we don't have 8 badges
	CheckEvent EVENT_ROCKET_PATH
	jr nz, .spawnRival ; no Mt Moon rival battle in RP
	CheckEvent EVENT_BEAT_MT_MOON_1_RIVAL
	ret z ; do nothing if we didn't beat the Mt Moon rival too (which must be after the Cinnabar one due to Waterfall)
.spawnRival
	ld a, HS_ROUTE_22_RIVAL_2
	ld [wMissableObjectIndex], a
	predef ShowObject
	SetEvents EVENT_2ND_ROUTE22_RIVAL_BATTLE, EVENT_ROUTE22_RIVAL_WANTS_BATTLE ; set up the vanilla event flags if we have 8 badges
	ret

ViridianNicknameHouse_TextPointers:
	dw ViridianHouseText1
	dw ViridianHouseText2
	dw ViridianHouseText3
	dw ViridianHouseText4
	; new, relocated Badge Expert
	dw ViridianHouseText5
	; new, gate
	dw ViridianHouseText6
	dw ViridianHouseText7
	; new house
	dw ViridianHouseText8
	dw ViridianHouseText9
	; signs
	dw ViridianHouseTextSign1

ViridianNicknameHouse_TextPointers_Rocket:
	dw GenericNPCText_RocketPath
	dw GenericNPCText_RocketPath
	dw ViridianHouseText3_RP ; Mon
	dw ViridianHouseText4 ; Clipboard
	; new, relocated Badge Expert
	dw ViridianHouseText5_RP
	; new, gate
	dw GenericNPCText_RocketPath
	dw GenericNPCText_RocketPath
	; new house
	dw GenericNPCText_RocketPath
	dw ViridianHouseText9_RP ; Mon
	; signs
	dw ViridianHouseTextSign1

ViridianHouseText1:
	text_far _ViridianHouseText1
	text_end

ViridianHouseText2:
	text_far _ViridianHouseText2
	text_end

ViridianHouseText3:
	text_asm
	ld hl, ViridianHouseText_1d5b1
	call PrintText
	ld a, SPEAROW
	call PlayCry
	call WaitForSoundToFinish
	jp TextScriptEnd

ViridianHouseText_1d5b1:
	text_far _ViridianHouseText_1d5b1
	text_end

ViridianHouseText4:
	text_far _ViridianHouseText4
	text_end

ViridianHouseText5: ; just a copy-and-paste from Cerulean Badge expert
	text_asm
	ld hl, CeruleanHouse2Text_74e77
	call PrintText
	xor a
	ld [wCurrentMenuItem], a
	ld [wListScrollOffset], a
.asm_74e23
	ld hl, CeruleanHouse2Text_74e7c
	call PrintText
	ld hl, BadgeItemList
	call LoadItemList
	ld hl, wItemList
	ld a, l
	ld [wListPointer], a
	ld a, h
	ld [wListPointer + 1], a
	xor a
	ld [wPrintItemPrices], a
	ld [wMenuItemToSwap], a
	ld a, SPECIALLISTMENU
	ld [wListMenuID], a
	call DisplayListMenuID
	jr c, .asm_74e60
	ld hl, TextPointers_74e86
	ld a, [wcf91]
	sub BOULDERBADGE
	add a
	ld d, $0
	ld e, a
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call PrintText
	jr .asm_74e23
.asm_74e60
	xor a
	ld [wListScrollOffset], a
	ld hl, CeruleanHouse2Text_74e81
	call PrintText
	jp TextScriptEnd

BadgeItemList:
	db 8 ; #
	db BOULDERBADGE
	db CASCADEBADGE
	db THUNDERBADGE
	db RAINBOWBADGE
	db SOULBADGE
	db MARSHBADGE
	db VOLCANOBADGE
	db EARTHBADGE
	db -1 ; end

CeruleanHouse2Text_74e77:
	text_far _CeruleanHouse2Text_74e77
	text_end

CeruleanHouse2Text_74e7c:
	text_far _CeruleanHouse2Text_74e7c
	text_end

CeruleanHouse2Text_74e81:
	text_far _CeruleanHouse2Text_74e81
	text_end

TextPointers_74e86:
	dw CeruleanHouse2Text_74e96
	dw CeruleanHouse2Text_74e9b
	dw CeruleanHouse2Text_74ea0
	dw CeruleanHouse2Text_74ea5
	dw CeruleanHouse2Text_74eaa
	dw CeruleanHouse2Text_74eaf
	dw CeruleanHouse2Text_74eb4
	dw CeruleanHouse2Text_74eb9

CeruleanHouse2Text_74e96:
	text_far _CeruleanHouse2Text_74e96
	text_end

CeruleanHouse2Text_74e9b:
	text_far _CeruleanHouse2Text_74e9b
	text_end

CeruleanHouse2Text_74ea0:
	text_far _CeruleanHouse2Text_74ea0
	text_end

CeruleanHouse2Text_74ea5:
	text_far _CeruleanHouse2Text_74ea5
	text_end

CeruleanHouse2Text_74eaa:
	text_far _CeruleanHouse2Text_74eaa
	text_end

CeruleanHouse2Text_74eaf:
	text_far _CeruleanHouse2Text_74eaf
	text_end

CeruleanHouse2Text_74eb4:
	text_far _CeruleanHouse2Text_74eb4
	text_end

CeruleanHouse2Text_74eb9:
	text_far _CeruleanHouse2Text_74eb9
	text_end

ViridianHouseTextSign1: ; new
	text_far _ViridianHouseTextSign1 ; new
	text_end

ViridianHouseText6: ; new
	text_far _ViridianHouseText6
	text_end

ViridianHouseText7: ; new
	text_asm
; if unlocked but not reached MEOWTH
	CheckHideShow HS_ROUTE_22_COIN_CASE_MEOWTH ; z flag if is SHOW, nz if is HIDE
	ld hl, ViridianHouseText7_Meowth
	jr z, .printAndEnd
; if already Champion
	CheckEvent EVENT_BEAT_LEAGUE_AT_LEAST_ONCE
	ld hl, ViridianHouseText7_Champion
	jr nz, .printAndEnd
; if unlocked but not beaten final rival
	CheckEvent EVENT_ROUTE22_RIVAL_WANTS_BATTLE
	jr z, .otherwise
	CheckEvent EVENT_2ND_ROUTE22_RIVAL_BATTLE
	ld hl, ViridianHouseText7_Rival2
	jr nz, .printAndEnd
; if unlocked and not missed first rival
	CheckEvent EVENT_1ST_ROUTE22_RIVAL_BATTLE
	ld hl, ViridianHouseText7_Rival1
	jr nz, .printAndEnd
.otherwise
	ld hl, ViridianHouseText7_Otherwise
.printAndEnd
	call PrintText
	jp TextScriptEnd

ViridianHouseText7_Rival1:
	text_far _ViridianHouseText7_Rival1
	text_end

ViridianHouseText7_Rival2:
	text_far _ViridianHouseText7_Rival2
	text_end

ViridianHouseText7_Champion:
	text_far _ViridianHouseText7_Champion
	text_end

ViridianHouseText7_Otherwise:
	text_far _ViridianHouseText7_Otherwise
	text_end

ViridianHouseText7_Meowth:
	text_far _ViridianHouseText7_Meowth
	text_end

ViridianHouseText8:
	text_far _ViridianHouseText8
	text_end

ViridianHouseText9:
	text_far _ViridianHouseText9
	text_asm
	ld a, ANNIHILAPE
	call PlayCry
	call WaitForSoundToFinish
	jp TextScriptEnd

; new for RP ==========================

ViridianHouseText5_RP:
	text_far _ViridianHouseText5_RP
	text_end

ViridianHouseText3_RP:
	text_asm
	ld hl, ViridianHouseText_1d5b1
	call PrintText
	ld a, SPEAROW
	call PlayCry
	call WaitForSoundToFinish
	SetEvent EVENT_RP_STEALING_POKEMON
	SetEvent EVENT_RP_SPECIAL_SPEARY_RENAMING
	ld c, 22
	ld b, SPEAROW
	call GivePokemon
	jp nc, TextScriptEnd
	ld a, HS_VIRIDIAN_NICKNAME_HOUSE_MON_1
	ld [wMissableObjectIndex], a
	predef HideObjectExtra2
	jp TextScriptEnd

ViridianHouseText9_RP:
	text_far _ViridianHouseText9
	text_asm
	ld a, ANNIHILAPE
	call PlayCry
	call WaitForSoundToFinish
	SetEvent EVENT_RP_STEALING_POKEMON
	ld c, 35
	ld b, ANNIHILAPE
	call GivePokemon
	jp nc, TextScriptEnd
	ld a, HS_VIRIDIAN_NICKNAME_HOUSE_MON_2
	ld [wMissableObjectIndex], a
	predef HideObjectExtra2
	jp TextScriptEnd
