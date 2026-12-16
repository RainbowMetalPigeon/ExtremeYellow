LoreleisRoom_Script:
	RPTextChooser LoreleisRoom_TextPointers, LoreleisRoom_TextPointers_Rocket
	call LoreleiShowOrHideExitBlock
	call EnableAutoTextBoxDrawing
	ld hl, LoreleisRoomTrainerHeaders
	ld de, LoreleisRoom_ScriptPointers
	ld a, [wLoreleisRoomCurScript]
	call ExecuteCurMapScriptInTable
	ld [wLoreleisRoomCurScript], a
	ret

LoreleiShowOrHideExitBlock:
; Blocks or clears the exit to the next room.
	ld hl, wCurrentMapScriptFlags
	bit 5, [hl]
	res 5, [hl]
	ret z
; new for RP
	CheckEvent EVENT_ROCKET_PATH
	jr z, .dontStopMusic
	CheckEvent EVENT_RP_BEAT_PINK_SIX_ISLAND
	jr z, .dontStopMusic
	CheckEvent EVENT_RP_ELIMINATED_LORELEI
	jr z, .dontStopMusic
	call StopAllMusic
.dontStopMusic
; BTV
	ld hl, wBeatLorelei
	set 1, [hl]
; new
	CheckEvent EVENT_RP_ELIMINATED_LORELEI
	jr nz, .freeExitToNextRoom
	CheckEvent EVENT_BEAT_LORELEIS_ROOM_TRAINER_0
	jr nz, .freeExitToNextRoom
	CheckEvent EVENT_BEAT_LORELEIS_ROOM_TRAINER_1
	jr nz, .freeExitToNextRoom
	CheckEvent EVENT_BEAT_LORELEIS_ROOM_TRAINER_2
	jr nz, .freeExitToNextRoom
	CheckEvent EVENT_BEAT_LORELEIS_ROOM_TRAINER_3
	jr nz, .freeExitToNextRoom
	CheckEvent EVENT_BEAT_LORELEIS_ROOM_TRAINER_4
; BTV
	jr z, .blockExitToNextRoom
.freeExitToNextRoom ; new
	ld a, $5
	jr .setExitBlock
.blockExitToNextRoom
	ld a, $24
.setExitBlock
	ld [wNewTileBlockID], a
	lb bc, 0, 2
	predef_jump ReplaceTileBlock

ResetLoreleiScript:
	xor a
	ld [wLoreleisRoomCurScript], a
	ld [wCurMapScript], a ; new, maybe unnecessary
	ret

LoreleisRoom_ScriptPointers:
	dw LoreleiScript0
	dw DisplayEnemyTrainerTextAndStartBattle
	dw LoreleiScript2
	dw LoreleiScript3
	dw LoreleiScript4
	; new for RP
	dw LoreleiScript5

LoreleiScript4:
	ret

LoreleiScriptWalkIntoRoom:
; Walk six steps upward.
	ld hl, wSimulatedJoypadStatesEnd
	ld a, D_UP
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld a, $6
	ld [wSimulatedJoypadStatesIndex], a
	call StartSimulatingJoypadStates
	ld a, $3
	ld [wLoreleisRoomCurScript], a
	ld [wCurMapScript], a
	ret

LoreleiScript0:
	ld hl, LoreleiEntranceCoords
	call ArePlayerCoordsInArray
	jp nc, CheckFightingMapTrainers
	xor a
	ldh [hJoyPressed], a
	ldh [hJoyHeld], a
	ld [wSimulatedJoypadStatesEnd], a
	ld [wSimulatedJoypadStatesIndex], a
	ld a, [wCoordIndex]
	cp $3  ; Is player standing one tile above the exit?
	jr c, .stopPlayerFromLeaving
	CheckAndSetEvent EVENT_AUTOWALKED_INTO_LORELEIS_ROOM
	jr z, LoreleiScriptWalkIntoRoom
.stopPlayerFromLeaving
	ld a, $2
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID  ; "Don't run away!"
	ld a, D_UP | B_BUTTON ; edited, to fix blocking Pikachu glitch
	ld [wSimulatedJoypadStatesEnd], a
	ld a, $1
	ld [wSimulatedJoypadStatesIndex], a
	call StartSimulatingJoypadStates
	ld a, $3
	ld [wLoreleisRoomCurScript], a
	ld [wCurMapScript], a
	ret

LoreleiEntranceCoords:
	dbmapcoord  4, 10
	dbmapcoord  5, 10
	dbmapcoord  4, 11
	dbmapcoord  5, 11
	db -1 ; end

LoreleiScript3:
	ld a, [wSimulatedJoypadStatesIndex]
	and a
	ret nz
	call Delay3
	xor a
	ld [wJoyIgnore], a
	ld [wLoreleisRoomCurScript], a
	ld [wCurMapScript], a
	ret

LoreleiScript2:
	call EndTrainerBattle
	ld a, [wIsInBattle]
	cp $ff
	jp z, ResetLoreleiScript
; we won
	CheckEvent EVENT_RP_BEAT_PINK_SIX_ISLAND
	jr z, .notChampionPink
; champion Pink
	ld a, 5
	ld [wLoreleisRoomCurScript], a
	ld [wCurMapScript], a
	ret
.notChampionPink
	ld a, $1
	ldh [hSpriteIndexOrTextID], a
	jp DisplayTextID

LoreleisRoom_TextPointers:
	dw LoreleiText1
	dw LoreleiDontRunAwayText

LoreleisRoom_TextPointers_Rocket:
	dw LoreleiText1_RP
	dw LoreleiDontRunAwayText

LoreleisRoomTrainerHeaders:
	def_trainers
LoreleisRoomTrainerHeader0:
	trainer EVENT_BEAT_LORELEIS_ROOM_TRAINER_0, 0, LoreleiBeforeBattleText, LoreleiEndBattleText, LoreleiAfterBattleText
LoreleisRoomTrainerHeader1:
	trainer EVENT_BEAT_LORELEIS_ROOM_TRAINER_1, 0, LoreleiBeforeBattleTextRematch, LoreleiEndBattleTextRematch, LoreleiAfterBattleTextRematch
LoreleisRoomTrainerHeader2:
	trainer EVENT_BEAT_LORELEIS_ROOM_TRAINER_2, 0, LoreleiBeforeBattleTextRematch2, LoreleiEndBattleTextRematch2, LoreleiAfterBattleTextRematch2
LoreleisRoomTrainerHeader3: ; for RP
	trainer EVENT_BEAT_LORELEIS_ROOM_TRAINER_3, 0, LoreleiBeforeBattleText_RP, LoreleiEndBattleText_RP, LoreleiAfterBattleText_RP
LoreleisRoomTrainerHeader4: ; for RP
	trainer EVENT_BEAT_LORELEIS_ROOM_TRAINER_4, 0, LoreleiBeforeBattleText_RP_Pink, LoreleiEndBattleText_RP_Pink, LoreleiAfterBattleText_RP_Pink
	db -1 ; end

LoreleiText1: ; edited
	text_asm
; new, check if we beat League rematch AND at least one Sevii Sage
	CheckEvent EVENT_BEAT_CHAMPION_FINAL_REMATCH
	jr z, .firstRematch
	CheckEvent EVENT_SEVII_BEAT_AT_LEAST_ONE_SHRINE_SAGE
	ld hl, LoreleisRoomTrainerHeader2
	jr z, .firstRematch
	call TalkToTrainer
	ld a, 3
	ld [wTrainerNo], a
	jp TextScriptEnd
.firstRematch ; new, check if we beat all gyms leaders in their gym rematches
	CheckEvent EVENT_BEAT_ALL_GYMS_REMATCH
	ld hl, LoreleisRoomTrainerHeader1
	jr z, .notRematch
	call TalkToTrainer
	ld a, 2
	ld [wTrainerNo], a
	jp TextScriptEnd
.notRematch
; end rematches check
	ld hl, LoreleisRoomTrainerHeader0
	call TalkToTrainer
	jp TextScriptEnd

LoreleiBeforeBattleText:
	text_far _LoreleiBeforeBattleText
	text_end

LoreleiEndBattleText:
	text_far _LoreleiEndBattleText
	text_end

LoreleiAfterBattleText:
	text_far _LoreleiAfterBattleText
	text_end

LoreleiDontRunAwayText:
	text_far _LoreleiDontRunAwayText
	text_end

; new -------------------------------

LoreleiBeforeBattleTextRematch:
	text_far _LoreleiBeforeBattleTextRematch
	text_end

LoreleiEndBattleTextRematch:
	text_far _LoreleiEndBattleTextRematch
	text_end

LoreleiAfterBattleTextRematch:
	text_far _LoreleiAfterBattleTextRematch
	text_end

LoreleiBeforeBattleTextRematch2:
	text_far _LoreleiBeforeBattleTextRematch2
	text_end

LoreleiEndBattleTextRematch2:
	text_far _LoreleiEndBattleTextRematch2
	text_end

LoreleiAfterBattleTextRematch2:
	text_far _LoreleiAfterBattleTextRematch2
	text_end

; new for RP =======================

LoreleiText1_RP:
	text_asm
	SetEvent EVENT_RP_USE_VANILLA_BATTLE_MESSAGES
	CheckEvent EVENT_RP_BEAT_PINK_SIX_ISLAND
	jr nz, .championPink
; pre-Giovanni death
	ld hl, LoreleisRoomTrainerHeader3
	call TalkToTrainer
	ld a, 4
	jr .gotTrainerNumber
.championPink
	ld hl, LoreleisRoomTrainerHeader4
	call TalkToTrainer
	ld a, 3
.gotTrainerNumber
	ld [wTrainerNo], a
	jp TextScriptEnd

LoreleiBeforeBattleText_RP:
	text_far _LoreleiBeforeBattleText_RP
	text_end

LoreleiEndBattleText_RP:
	text_far _LoreleiEndBattleText_RP
	text_end

LoreleiAfterBattleText_RP:
	text_far _LoreleiAfterBattleText_RP
	text_end

LoreleiBeforeBattleText_RP_Pink:
	text_far _LoreleiBeforeBattleText_RP_Pink
	text_end

LoreleiEndBattleText_RP_Pink:
	text_far _LoreleiEndBattleText_RP_Pink
	text_end

LoreleiAfterBattleText_RP_Pink:
	text_far _LoreleiAfterBattleText_RP_Pink
	text_end

LoreleiScript5:
	ld a, $1
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
; kill Lorelei
    call GBFadeOutToWhite
    call GBFadeInFromWhite
    call GBFadeOutToWhite
    call GBFadeInFromWhite
    call GBFadeOutToBlack
	call StopMusic
    ld c, 60
    call DelayFrames
	ld c, BANK(SFX_Push_Boulder_1)
	ld a, SFX_PUSH_BOULDER
	call PlayMusic
	ld a, HS_LORELEIS_ROOM_LORELEI
	ld [wMissableObjectIndex], a
	predef HideObject
	call UpdateSprites
    ld c, 100
    call DelayFrames
    call GBFadeInFromBlack
	SetEvent EVENT_RP_ELIMINATED_LORELEI
	jp ResetLoreleiScript
