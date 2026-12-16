ChampionsRoom_Script:
	RPTextChooser ChampionsRoom_TextPointers, ChampionsRoom_TextPointers_Rocket
	call ChampionsRoomAndHoFStopMusic_RP ; new for RP
	call EnableAutoTextBoxDrawing
	ld hl, ChampionsRoom_ScriptPointers
	ld a, [wChampionsRoomCurScript]
	call CallFunctionInTable
	ret

ResetGaryScript:
	xor a
	ld [wJoyIgnore], a
	ld [wChampionsRoomCurScript], a
	ret

ChampionsRoom_ScriptPointers:
	dw GaryScript0
	dw GaryScript1 ; it starts here because of AgatasRoom
	dw GaryScript2
	dw GaryScript3
	dw GaryScript4
	dw GaryScript5
	dw GaryScript6
	dw GaryScript7
	dw GaryScript8
	dw GaryScript9
	dw GaryScript10
	dw GaryScript2ndBattle ; 11
	; new for RP
	dw GaryScriptRP1 ; 12
	dw GaryScriptRP2 ; 13
	dw GaryScriptRP3 ; 14
	; for RP Pink
	dw GaryScriptRP4 ; 15
	dw GaryScriptRP5 ; 16

; ==================================

GaryScript0:
	ret

; ==================================

GaryScript1: ; it starts here because of AgatasRoom
; new for RP: Rival already killed in an earlier run (lost to HoF Oak), so the room stays empty
	CheckEvent EVENT_ROCKET_PATH
	jr z, .rivalAlive
	CheckEvent EVENT_RP_BEAT_PINK_SIX_ISLAND
	jr nz, .rivalAlive
	CheckEvent EVENT_BEAT_CHAMPION_RIVAL
	jp nz, ResetGaryScript
.rivalAlive
	ld a, $ff
	ld [wJoyIgnore], a
	ld hl, wSimulatedJoypadStatesEnd
	ld de, GaryEntrance_RLEMovement
	call DecodeRLEList
	dec a
	ld [wSimulatedJoypadStatesIndex], a
	call StartSimulatingJoypadStates
; new/edited for RP
	CheckEvent EVENT_ROCKET_PATH
	ld a,  2 ; HP
	jr z, .changeScript
	CheckEvent EVENT_RP_BEAT_PINK_SIX_ISLAND
	ld a, 12 ; RP -> GaryScriptRP1
	jr z, .changeScript
	ld a, 15 ; RP, vs Pink -> GaryScriptRP4
.changeScript
; BTV
	ld [wChampionsRoomCurScript], a
	ret

GaryEntrance_RLEMovement:
	db D_UP, 1
	db D_RIGHT, 1
	db D_UP, 3
	db -1 ; end

; ==================================

GaryScript2:
	ld a, [wSimulatedJoypadStatesIndex]
	and a
	ret nz
	call Delay3
	xor a
	ld [wJoyIgnore], a
	ld hl, wOptions
	res 7, [hl]  ; Turn on battle animations to make the battle feel more epic.
	ld a, $1
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
	call Delay3
	ld hl, wd72d
	set 6, [hl]
	set 7, [hl]
	ld a, OPP_RIVAL3
	ld [wCurOpponent], a

; select which team to use during the encounter
	CheckEvent EVENT_BEAT_CHAMPION_FINAL_REMATCH
	jr z, .noFinalRematch
	CheckEvent EVENT_SEVII_BEAT_AT_LEAST_ONE_SHRINE_SAGE
	jr nz, .loadTeamNumber32
.noFinalRematch
	CheckEvent EVENT_BEAT_LEAGUE_AT_LEAST_ONCE ; have we beaten the game at least once?
	jr z, .loadTeamNumber1 ; if not, proceed with loading the team number 1
	; if we did beat the game at least once, we need to check if it's the post-gym-leader-rematch team or not
	CheckEvent EVENT_BEAT_ALL_GYMS_REMATCH
	jr z, .loadTeamNumber3
	; if we arrived here, then it's post-game and post-gym-rematches
	jr .loadTeamNumber5

.loadTeamNumber32
	ld hl, GaryDefeatedText_AG_FR
	ld de, GaryVictoryText_AG_FR
	call SaveEndBattleTextPointers
	ld a, 32
	jr .continuePostLoadingTeam1
.loadTeamNumber1
	ld hl, GaryDefeatedText_BG
	ld de, GaryVictoryText_BG
	call SaveEndBattleTextPointers
	ld a, 1
	jr .continuePostLoadingTeam1
.loadTeamNumber3
	ld hl, GaryDefeatedText_AG_BGR
	ld de, GaryVictoryText_AG_BGR
	call SaveEndBattleTextPointers
	ld a, 3
	jr .continuePostLoadingTeam1
.loadTeamNumber5
	ld hl, GaryDefeatedText_AG_AGR
	ld de, GaryVictoryText_AG_AGR
	call SaveEndBattleTextPointers
	ld a, 5
.continuePostLoadingTeam1
	ld [wTrainerNo], a
	ld a, 1                          ; new, to go beyond 200
	ld [wIsTrainerBattle], a         ; new, to go beyond 200

	xor a
	ldh [hJoyHeld], a
	ld a, 11 ; edited, to be changed if I rearrange all the scripts
	ld [wChampionsRoomCurScript], a
	ret

; ==================================

GaryScript2ndBattle:
	ld a, [wIsInBattle]
	cp $ff
	jp z, ResetGaryScript

	xor a                            ; new, to go beyond 200
	ld [wIsTrainerBattle], a         ; new, to go beyond 200
	ld a, [wSimulatedJoypadStatesIndex]
	and a
	ret nz
	call Delay3
	xor a
	ld [wJoyIgnore], a

	CheckEvent EVENT_BEAT_LEAGUE_AT_LEAST_ONCE
	jr z, .firstTimeAtLeague
; we are here if it's post-game. We need to display the question for the second battle,
; and if we agree, we choose the team depending on the rematches with the gym leaders
	ld a, 8 ; all the other checks and text displaying are left to this text
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
	jr .postTextNotFirstTimeAtLeague
.firstTimeAtLeague
	ld a, 7
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
	ld hl, GaryDefeatedText2ndBattle_BG
	ld de, GaryVictoryText2ndBattle_BG
	call SaveEndBattleTextPointers
	ld a, $2
	ld [wTrainerNo], a
	ld a, 1                          ; new, to go beyond 200
	ld [wIsTrainerBattle], a         ; new, to go beyond 200
	call Delay3
	ld hl, wd72d
	set 6, [hl]
	set 7, [hl]
	ld a, OPP_RIVAL3
	ld [wCurOpponent], a

.postTextNotFirstTimeAtLeague
	xor a
	ldh [hJoyHeld], a
	ld a, $3
	ld [wChampionsRoomCurScript], a
	ret

; ==================================

GaryScript3:
	ld a, [wIsInBattle]
	cp $ff
	jp z, ResetGaryScript

	xor a                            ; new, to go beyond 200
	ld [wIsTrainerBattle], a         ; new, to go beyond 200
	call UpdateSprites
	SetEvent EVENT_BEAT_CHAMPION_RIVAL

; new, set the flag for the supervictory, if appropriate
	CheckEvent EVENT_BEAT_ALL_GYMS_REMATCH
	jr z, .continue
	CheckEvent EVENT_ENGAGED_CHAMPION_FINAL_REMATCH
	jr z, .continue
	SetEvent EVENT_BEAT_CHAMPION_FINAL_REMATCH
	SetEvent EVENT_SS_ANNE_RETURNED ; this makes the SS Anne return, which in turn allows to battle PIGEON (used to be the above one, disentagled for RP)
.continue
; BTV

	ld a, $f0
	ld [wJoyIgnore], a
	ld a, $1
	ldh [hSpriteIndexOrTextID], a
	call GaryScript_f0JoyIgnoreDisplayTextffJoyIgnore
	ld a, $1
	ldh [hSpriteIndex], a
	call SetSpriteMovementBytesToFF
	ld a, $4
	ld [wChampionsRoomCurScript], a
	ret

; ==================================

GaryScript4: ; Oak calls you and walks towards you
	farcall Music_Cities1AlternateTempo
; Oak calls you two
	ld a, $2
	ldh [hSpriteIndexOrTextID], a
	call GaryScript_f0JoyIgnoreDisplayTextffJoyIgnore
; prepare Oak for movement?
	ld a, $2
	ldh [hSpriteIndex], a
	call SetSpriteMovementBytesToFF
; Oak walks upward
	ld de, OakEntranceAfterVictoryMovement
	ld a, $2
	ldh [hSpriteIndex], a
	call MoveSprite
; Show Oak (interesting that it's done now and not before the movement)
	ld a, HS_CHAMPIONS_ROOM_OAK
	ld [wMissableObjectIndex], a
	predef ShowObjectExtra ; edited, new HS function
; new, Blue facing downward, testing
	ld a, $1
	ldh [hSpriteIndex], a
	ld a, SPRITE_FACING_DOWN
	ldh [hSpriteFacingDirection], a
	call SetSpriteFacingDirectionAndDelay
	lb bc, STAY, DOWN
	call ChangeSpriteMovementBytes ; new from Engeze
	lb de, 1, SPRITE_FACING_DOWN
	callfar ChangeSpriteFacing ; new Pigeon approach
; load next script
	ld a, $5
	ld [wChampionsRoomCurScript], a
	ret

OakEntranceAfterVictoryMovement:
	db NPC_MOVEMENT_UP
	db NPC_MOVEMENT_UP
	db NPC_MOVEMENT_UP
	db NPC_MOVEMENT_UP
	db NPC_MOVEMENT_UP
	db -1 ; end

; ==================================

; all changes of direction and talkings here, pre-postgame only
GaryScript5:
	ld a, [wd730]
	bit 0, a
	ret nz
; player facing Oak
	ld a, PLAYER_DIR_LEFT
	ld [wPlayerMovingDirection], a
; Blue facing Oak
	ld a, $1
	ldh [hSpriteIndex], a
	ld a, SPRITE_FACING_LEFT
	ldh [hSpriteFacingDirection], a
	call SetSpriteFacingDirectionAndDelay
	lb bc, STAY, LEFT
	call ChangeSpriteMovementBytes ; new from Engeze
	lb de, 1, SPRITE_FACING_LEFT
	callfar ChangeSpriteFacing ; new Pigeon approach
; Oak facing Rival
	ld a, $2
	ldh [hSpriteIndex], a
	ld a, SPRITE_FACING_RIGHT
	ldh [hSpriteFacingDirection], a
	call SetSpriteFacingDirectionAndDelay
	lb bc, STAY, RIGHT
	call ChangeSpriteMovementBytes ; new from Engeze
	lb de, 2, SPRITE_FACING_RIGHT
	callfar ChangeSpriteFacing ; new Pigeon approach
; load script 6 for post-game interactions
	CheckEvent EVENT_BEAT_LEAGUE_AT_LEAST_ONCE
	jr z, .notPostGame ; if not, continue with end-game stuff
; if yes, load post-game script
	ld a, $6
	ld [wChampionsRoomCurScript], a
	ret
.notPostGame ; --------------------
; Oak & Rival talk
	ld a, 4
	ldh [hSpriteIndexOrTextID], a
	call GaryScript_f0JoyIgnoreDisplayTextffJoyIgnore
; Oak facing Player
	ld a, $2
	ldh [hSpriteIndex], a
	ld a, SPRITE_FACING_DOWN
	ldh [hSpriteFacingDirection], a
	call SetSpriteFacingDirectionAndDelay
	lb bc, STAY, DOWN
	call ChangeSpriteMovementBytes ; new from Engeze
	lb de, 2, SPRITE_FACING_DOWN
	callfar ChangeSpriteFacing ; new Pigeon approach
; Oak talks
	ld a, 5
	ldh [hSpriteIndexOrTextID], a
	call GaryScript_f0JoyIgnoreDisplayTextffJoyIgnore
; Oak facing Rival
	ld a, $2
	ldh [hSpriteIndex], a
	ld a, SPRITE_FACING_RIGHT
	ldh [hSpriteFacingDirection], a
	call SetSpriteFacingDirectionAndDelay
	lb bc, STAY, RIGHT
	call ChangeSpriteMovementBytes ; new from Engeze
	lb de, 2, SPRITE_FACING_RIGHT
	callfar ChangeSpriteFacing ; new Pigeon approach
; Oak and Rival talk
	ld a, 9
	ldh [hSpriteIndexOrTextID], a
	call GaryScript_f0JoyIgnoreDisplayTextffJoyIgnore
; let the hug sink in for a bit... :)
	ld c, 200 ; feel about right :)
	call DelayFrames
; load next script
	ld a, $7
	ld [wChampionsRoomCurScript], a
	ret

; ==================================

; all changes of direction and talkings here, postgame only
GaryScript6:
; Oak talks
	ld a, 10
	ldh [hSpriteIndexOrTextID], a
	call GaryScript_f0JoyIgnoreDisplayTextffJoyIgnore
; load next script
	ld a, $7
	ld [wChampionsRoomCurScript], a
	ret

; ==================================

GaryScript7: ; Oak faces and talks to Player and then leaves the room for the HoF
; Blue facing Oak (why is it even necessary to re-state this?)
	ld a, $1
	ldh [hSpriteIndex], a
	ld a, SPRITE_FACING_LEFT
	ldh [hSpriteFacingDirection], a
	call SetSpriteFacingDirectionAndDelay
	lb bc, STAY, LEFT
	call ChangeSpriteMovementBytes ; new from Engeze
	lb de, 1, SPRITE_FACING_LEFT
	callfar ChangeSpriteFacing ; new Pigeon approach
; Oak facing Player
	ld a, $2
	ldh [hSpriteIndex], a
	xor a ; SPRITE_FACING_DOWN
	ldh [hSpriteFacingDirection], a
	call SetSpriteFacingDirectionAndDelay
	lb bc, STAY, DOWN
	call ChangeSpriteMovementBytes ; new from Engeze
	lb de, 2, SPRITE_FACING_DOWN
	callfar ChangeSpriteFacing ; new Pigeon approach
; Oak talks
	ld a, 6
	ldh [hSpriteIndexOrTextID], a
	call GaryScript_f0JoyIgnoreDisplayTextffJoyIgnore
; Oak walks towards HoF
	ld de, OaksExitGaryRoomMovement
	ld a, $2
	ldh [hSpriteIndex], a
	call MoveSprite
; Blue walks towards HoF (oh cute, they walk together :3)
	ld de, OaksExitGaryRoomMovement
	ld a, $1
	ldh [hSpriteIndex], a
	call MoveSprite
; load nextr script
	ld a, $8
	ld [wChampionsRoomCurScript], a
	ret

OaksExitGaryRoomMovement:
	db NPC_MOVEMENT_UP
	db NPC_MOVEMENT_UP
	db -1 ; end

; ==================================

GaryScript8: ; hide the Oaks
	ld a, [wd730]
	bit 0, a
	ret nz
; hide Oak
	ld a, HS_CHAMPIONS_ROOM_OAK
	ld [wMissableObjectIndex], a
	predef HideObjectExtra ; edited, new HS function
; hide Rival
	ld a, HS_CHAMPIONS_ROOM_RIVAL
	ld [wMissableObjectIndex], a
	predef HideObjectExtra ; edited, new HS function
; load next script
	ld a, $9
	ld [wChampionsRoomCurScript], a
	ret

; ==================================

GaryScript9:
	ld a, $ff
	ld [wJoyIgnore], a
	ld hl, wSimulatedJoypadStatesEnd
	ld de, WalkToHallOfFame_RLEMovment
	call DecodeRLEList
	dec a
	ld [wSimulatedJoypadStatesIndex], a
	call StartSimulatingJoypadStates
	ld a, 10
	ld [wChampionsRoomCurScript], a
	ret

WalkToHallOfFame_RLEMovment:
	db D_UP, 4
;	db D_LEFT, 1 ; not needed anymore, but makes the HoF movements flow better?
	db -1 ; end

; ==================================

GaryScript10:
	ld a, [wSimulatedJoypadStatesIndex]
	and a
	ret nz
	xor a
	ld [wJoyIgnore], a
	ld a, $0
	ld [wChampionsRoomCurScript], a
	ret

; ==================================

GaryScript_f0JoyIgnoreDisplayTextffJoyIgnore:
	ld a, $f0
	ld [wJoyIgnore], a
	call DisplayTextID
	ld a, $ff
	ld [wJoyIgnore], a
	ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

ChampionsRoom_TextPointers: ; goddess, the order is such a mess xD
	dw GaryText1				;  1 - before/after first battle(s, including rematches)
	dw GaryText2				;  2 - simply Oak that calls you
	dw GaryText3_RP				;  3 - new, Pink, only for RP
	; scripts
	dw GaryText3				;  4 - Oak compliments Rival, Rival embarassed
	dw GaryText4				;  5 - Oak compliments Player, Rival silent
	dw GaryText5				;  6 - Oak come with me to HoF
	dw GaryText2ndBattle_BG		;  7 - second battle, before post game
	dw GaryText2ndBattle_AG		;  8 - second battle, post game, asking if we want to do it
	dw GaryText6                ;  9 - long emotional conversation between Oak and Rival
	dw GaryText7				; 10 - Oak compliments Rival and Player for having repeated their achievements

ChampionsRoom_TextPointers_Rocket:
	dw GaryText1_RP
	dw GenericNPCText_RocketPath ; unused
	dw GaryText3_RP				 ; 3 - new, Pink, only for RP
	; scripts
	dw GaryTextScript1_RP ; 4
	dw GaryTextScript2_RP ; 5
	dw GaryTextScript3_RP ; 6
	dw GaryTextScript4_RP ; 7
	dw GaryTextScript5_RP ; 8

; ==================================

GaryText1:
	text_asm
	CheckEvent EVENT_BEAT_CHAMPION_FINAL_REMATCH
	jr z, .noFinalRematch
	CheckEvent EVENT_SEVII_BEAT_AT_LEAST_ONE_SHRINE_SAGE
	jr z, .noFinalRematch
; final rematch
	CheckEvent EVENT_BEAT_CHAMPION_RIVAL
	ld hl, GaryChampionIntroText_AG_FR
	jr z, .printText
	ld hl, GaryText_OWPostDefeat_AG_FR
	jr .printText
.noFinalRematch
	CheckEvent EVENT_BEAT_LEAGUE_AT_LEAST_ONCE
	jr nz, .postGame
; first time at the League
	CheckEvent EVENT_BEAT_CHAMPION_RIVAL
	ld hl, GaryChampionIntroText_BG
	jr z, .printText
	ld hl, GaryText_OWPostDefeat_BG
	jr .printText
.postGame
	CheckEvent EVENT_BEAT_ALL_GYMS_REMATCH
	jr nz, .postGymRematches
; post game, but gym rematches not completed
	CheckEvent EVENT_BEAT_CHAMPION_RIVAL
	ld hl, GaryChampionIntroText_AG_BGR
	jr z, .printText
	ld hl, GaryText_OWPostDefeat_AG_BGR
	jr .printText
.postGymRematches ; post game and gym rematches completed
	CheckEvent EVENT_BEAT_CHAMPION_RIVAL
	ld hl, GaryChampionIntroText_AG_AGR
	jr z, .printText
	ld hl, GaryText_OWPostDefeat_AG_AGR
	jr .printText
.printText
	call PrintText
	jp TextScriptEnd

; --------

GaryChampionIntroText_BG:
	text_far _GaryChampionIntroText_BG
	text_end

GaryText_OWPostDefeat_BG:
	text_far _GaryText_OWPostDefeat_BG
	text_end

GaryDefeatedText_BG:
	text_far _GaryDefeatedText_BG
	text_end

GaryVictoryText_BG:
	text_far _GaryVictoryText_BG
	text_end

; --------

GaryChampionIntroText_AG_BGR:
	text_far _GaryChampionIntroText_AG_BGR
	text_end

GaryText_OWPostDefeat_AG_BGR:
	text_far _GaryText_OWPostDefeat_AG_BGR
	text_end

GaryDefeatedText_AG_BGR:
	text_far _GaryDefeatedText_AG_BGR
	text_end

GaryVictoryText_AG_BGR:
	text_far _GaryVictoryText_AG_BGR
	text_end

; --------

GaryChampionIntroText_AG_AGR:
	text_far _GaryChampionIntroText_AG_AGR
	text_end

GaryText_OWPostDefeat_AG_AGR:
	text_far _GaryText_OWPostDefeat_AG_AGR
	text_end

GaryDefeatedText_AG_AGR:
	text_far _GaryDefeatedText_AG_AGR
	text_end

GaryVictoryText_AG_AGR:
	text_far _GaryVictoryText_AG_AGR
	text_end

; --------

GaryChampionIntroText_AG_FR:
	text_far _GaryChampionIntroText_AG_FR
	text_end

GaryText_OWPostDefeat_AG_FR:
	text_far _GaryText_OWPostDefeat_AG_FR
	text_end

GaryDefeatedText_AG_FR:
	text_far _GaryDefeatedText_AG_FR
	text_end

GaryVictoryText_AG_FR:
	text_far _GaryVictoryText_AG_FR
	text_end

; ==================================

GaryText2:
	text_far _GaryText2
	text_end

; ==================================

GaryText3:
	text_asm
	ld hl, GaryText3_OakCompliment
	call PrintText
	ld hl, GaryText3_RivalEmbarassed
	call PrintText
	jp TextScriptEnd

; --------

GaryText3_OakCompliment:
	text_far _GaryText3_OakCompliment
	text_end

GaryText3_RivalEmbarassed:
	text_far _GaryText3_RivalEmbarassed
	text_end

; ==================================

GaryText4:
	text_asm
	ld hl, GaryText4_OakAcknowledgePlayer
	call PrintText
	ld hl, GaryText4_RivalSore
	call PrintText
	jp TextScriptEnd

GaryText4_OakAcknowledgePlayer:
	text_far _GaryText4_OakAcknowledgePlayer
	text_end

GaryText4_RivalSore:
	text_far _GaryText4_RivalSore
	text_end

; ==================================

GaryText6:
	text_asm
	ld hl, GaryText6_OakScoldsRival
	call PrintText
	ld c, 20 ; testing
	call DelayFrames
	ld hl, GaryText6_RivalGrudge
	call PrintText
	ld c, 20 ; testing
	call DelayFrames
	ld hl, GaryText6_OakAmaze
	call PrintText
	ld c, 20 ; testing
	call DelayFrames
	ld hl, GaryText6_RivalUnbelief
	call PrintText
	ld c, 20 ; testing
	call DelayFrames
	ld hl, GaryText6_OakSorrow
	call PrintText
	ld c, 20 ; testing
	call DelayFrames
	ld hl, GaryText6_RivalSobbing
	call PrintText
	ld c, 20 ; testing
	call DelayFrames
	ld hl, GaryText6_OakHug
	call PrintText
	jp TextScriptEnd

GaryText6_OakScoldsRival:
	text_far _GaryText6_OakScoldsRival
	text_end

GaryText6_RivalGrudge:
	text_far _GaryText6_RivalGrudge
	text_end

GaryText6_OakAmaze:
	text_far _GaryText6_OakAmaze
	text_end

GaryText6_RivalUnbelief:
	text_far _GaryText6_RivalUnbelief
	text_end

GaryText6_OakSorrow:
	text_far _GaryText6_OakSorrow
	text_end

GaryText6_RivalSobbing:
	text_far _GaryText6_RivalSobbing
	text_end

GaryText6_OakHug:
	text_far _GaryText6_OakHug
	text_end

; ==================================

GaryText7:
	text_asm
	ld hl, GaryText7_OakYouDidItAgain
	call PrintText
	jp TextScriptEnd

GaryText7_OakYouDidItAgain:
	text_far _GaryText7_OakYouDidItAgain
	text_end

; ==================================

GaryText5:
	text_asm
	CheckEvent EVENT_BEAT_LEAGUE_AT_LEAST_ONCE
	jr nz, .postGame
	ld hl, GaryText5_OakLetsCelebrate
	jr .printText
.postGame
	ld hl, GaryText5_OakLetsCelebrate_AG
.printText
	call PrintText
	jp TextScriptEnd

GaryText5_OakLetsCelebrate:
	text_far _GaryText5_OakLetsCelebrate
	text_end

GaryText5_OakLetsCelebrate_AG:
	text_far _GaryText5_OakLetsCelebrate_AG
	text_end

; ==================================

GaryText2ndBattle_BG:
	text_far _GaryText2ndBattle_BG
	text_end

GaryDefeatedText2ndBattle_BG:
	text_far _GaryDefeatedText2ndBattle_BG
	text_end

GaryVictoryText2ndBattle_BG:
	text_far _GaryVictoryText2ndBattle_BG
	text_end

; --------

GaryText2ndBattle_AG: ; beefy text that is de facto the script handling the second fight, it's all here to avoid the need to press A twice to advance
	text_asm
	ld hl, GaryText2ndBattle_AG_txtPointer ; maybe misleading name, but it's the common "wanna fight my second team?"
	call PrintText
	call YesNoChoice
	ld a, [wCurrentMenuItem] ; YES=0, NO=1
	and a ; z flag set if a=0=YES, so if we go for the second battle
	jr z, .yesSecondBattleOptional ; if we accept to do the second battle
	ld hl, GaryText2ndBattle_AG_Refused
	call PrintText
	jp .noSecondBattle ; if we refuse to do the second battle
.yesSecondBattleOptional
; select which team to use during the encounter
; if we did beat the game at least once, we need to check if it's the post-gym-leader-rematch team or not
	CheckEvent EVENT_BEAT_CHAMPION_FINAL_REMATCH
	jr z, .noFinalRematch
	CheckEvent EVENT_SEVII_BEAT_AT_LEAST_ONE_SHRINE_SAGE
	jr z, .noFinalRematch
; final rematch
	ld hl, GaryText2ndBattle_AG_FR
	call PrintText
	ld hl, GaryDefeatedText2ndBattle_AG_FR
	ld de, GaryVictoryText2ndBattle_AG_FR
	call SaveEndBattleTextPointers
	ld a, 33
	ld [wTrainerNo], a
	jr .finishSettingBattleParameters
.noFinalRematch
	CheckEvent EVENT_BEAT_ALL_GYMS_REMATCH
	jr z, .loadTeamNumber4
; if we arrived here, then it's post-game and post-gym-rematches
	jr .loadTeamNumber6
.loadTeamNumber4
	ld hl, GaryText2ndBattle_AG_BGL
	call PrintText
	ld hl, GaryDefeatedText2ndBattle_AG_BGL
	ld de, GaryVictoryText2ndBattle_AG_BGL
	call SaveEndBattleTextPointers
	ld a, $4
	ld [wTrainerNo], a
	jr .finishSettingBattleParameters
.loadTeamNumber6
	SetEvent EVENT_ENGAGED_CHAMPION_FINAL_REMATCH ; new, testing
	ld hl, GaryText2ndBattle_AG_AGL
	call PrintText
	ld hl, GaryDefeatedText2ndBattle_AG_AGL
	ld de, GaryVictoryText2ndBattle_AG_AGL
	call SaveEndBattleTextPointers
	ld a, $6
	ld [wTrainerNo], a
.finishSettingBattleParameters
	ld a, 1                          ; new, to go beyond 200
	ld [wIsTrainerBattle], a         ; new, to go beyond 200
	call Delay3
	ld hl, wd72d
	set 6, [hl]
	set 7, [hl]
	ld a, OPP_RIVAL3
	ld [wCurOpponent], a
.noSecondBattle
	jp TextScriptEnd

GaryText2ndBattle_AG_txtPointer: ; maybe misleading naming
	text_far _GaryText2ndBattle_AG
	text_end

GaryText2ndBattle_AG_Refused:
	text_far _GaryText2ndBattle_AG_Refused
	text_end

; --------

GaryText2ndBattle_AG_BGL:
	text_far _GaryText2ndBattle_AG_BGL
	text_end

GaryDefeatedText2ndBattle_AG_BGL:
	text_far _GaryDefeatedText2ndBattle_AG_BGL
	text_end

GaryVictoryText2ndBattle_AG_BGL:
	text_far _GaryVictoryText2ndBattle_AG_BGL
	text_end

; --------

GaryText2ndBattle_AG_AGL:
	text_far _GaryText2ndBattle_AG_AGL
	text_end

GaryDefeatedText2ndBattle_AG_AGL:
	text_far _GaryDefeatedText2ndBattle_AG_AGL
	text_end

GaryVictoryText2ndBattle_AG_AGL:
	text_far _GaryVictoryText2ndBattle_AG_AGL
	text_end

; --------

GaryText2ndBattle_AG_FR:
	text_far _GaryText2ndBattle_AG_FR
	text_end

GaryDefeatedText2ndBattle_AG_FR:
	text_far _GaryDefeatedText2ndBattle_AG_FR
	text_end

GaryVictoryText2ndBattle_AG_FR:
	text_far _GaryVictoryText2ndBattle_AG_FR
	text_end

; new for RP ======================================================

GaryScriptRP1:
	ld a, [wSimulatedJoypadStatesIndex]
	and a
	ret nz
; finished waiting movement
	call Delay3
	xor a
	ld [wJoyIgnore], a
	ld hl, wOptions
	res 7, [hl] ; Turn on battle animations to make the battle feel more epic.
	ld a, 1
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
	call Delay3
	ld hl, wd72d
	set 6, [hl]
	set 7, [hl]
	ld hl, ChampionsRoomGaryDefeatedText_RP
	ld de, ChampionsRoomGaryVictoryText_RP
	call SaveEndBattleTextPointers
	SetEvent EVENT_RP_USE_VANILLA_BATTLE_MESSAGES
	ld a, OPP_RIVAL3
	ld [wCurOpponent], a
	ld a, 35
	ld [wTrainerNo], a
	ld a, 1                          ; new, to go beyond 200
	ld [wIsTrainerBattle], a         ; new, to go beyond 200
	xor a
	ldh [hJoyHeld], a
	ld a, 13
	ld [wChampionsRoomCurScript], a
	ret

; ---------------------

GaryScriptRP2:
	ld a, [wIsInBattle]
	cp $ff
	jp z, ResetGaryScript
; we won
	xor a                            ; new, to go beyond 200
	ld [wIsTrainerBattle], a         ; new, to go beyond 200
	call Delay3
	xor a
	ld [wJoyIgnore], a
	ld a, 4
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
	ld hl, ChampionsRoomGaryDefeatedText2_RP
	ld de, ChampionsRoomGaryVictoryText2_RP
	call SaveEndBattleTextPointers
	SetEvent EVENT_RP_USE_VANILLA_BATTLE_MESSAGES
	ld a, $2
	ld [wTrainerNo], a
	ld a, 1                          ; new, to go beyond 200
	ld [wIsTrainerBattle], a         ; new, to go beyond 200
	call Delay3
	ld hl, wd72d
	set 6, [hl]
	set 7, [hl]
	ld a, OPP_RIVAL3
	ld [wCurOpponent], a
	xor a
	ldh [hJoyHeld], a
	ld a, 14
	ld [wChampionsRoomCurScript], a
	ret

; ---------------------

GaryScriptRP3:
	ld a, [wIsInBattle]
	cp $ff
	jp z, ResetGaryScript
; we won
	xor a                            ; new, to go beyond 200
	ld [wIsTrainerBattle], a         ; new, to go beyond 200
	SetEvent EVENT_BEAT_CHAMPION_RIVAL
	ld a, $f0
	ld [wJoyIgnore], a
	ld a, 5
	ldh [hSpriteIndexOrTextID], a
	call GaryScript_f0JoyIgnoreDisplayTextffJoyIgnore
; flash, hide Blues
    call GBFadeOutToWhite
    call GBFadeInFromWhite
	
	ld a, 6
	ldh [hSpriteIndexOrTextID], a
	call GaryScript_f0JoyIgnoreDisplayTextffJoyIgnore

    call GBFadeOutToWhite
    call GBFadeInFromWhite
	
    call GBFadeOutToBlack
	
	call StopMusic

    ld c, 80
    call DelayFrames

	ld c, BANK(SFX_Push_Boulder_1) ; SFX_Push_Boulder_1 ; SFX_Collision_1
	ld a, SFX_PUSH_BOULDER ; SFX_PUSH_BOULDER ; SFX_COLLISION
	call PlayMusic
	
	ld a, HS_CHAMPIONS_ROOM_RIVAL
	ld [wMissableObjectIndex], a
	predef HideObjectExtra
	ld a, HS_HALL_OF_FAME_BLUE
	ld [wMissableObjectIndex], a
	predef HideObjectExtra

	call UpdateSprites

    ld c, 120
    call DelayFrames

    call GBFadeInFromBlack

	jp ResetGaryScript

; ---------------------

GaryText1_RP:
	text_far _GaryText1_RP
	text_end

ChampionsRoomGaryDefeatedText_RP:
	text_far _ChampionsRoomGaryDefeatedText_RP
	text_end

ChampionsRoomGaryVictoryText_RP:
	text_far _ChampionsRoomGaryVictoryText_RP
	text_end

GaryTextScript1_RP:
	text_far _GaryTextScript1_RP
	text_end

ChampionsRoomGaryDefeatedText2_RP:
	text_far _ChampionsRoomGaryDefeatedText2_RP
	text_end

ChampionsRoomGaryVictoryText2_RP:
	text_far _ChampionsRoomGaryVictoryText2_RP
	text_end

GaryTextScript2_RP:
	text_far _GaryTextScript2_RP
	text_end

GaryTextScript3_RP:
	text_far _GaryTextScript3_RP
	text_end

; for RP PINK ==================================

GaryScriptRP4:
	ld a, [wSimulatedJoypadStatesIndex]
	and a
	ret nz
; finished waiting movement
	call Delay3
	xor a
	ld [wJoyIgnore], a
	ld hl, wOptions
	res 7, [hl] ; Turn on battle animations to make the battle feel more epic.
	ld a, 3
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
	call Delay3
	ld hl, wd72d
	set 6, [hl]
	set 7, [hl]
	ld hl, ChampionsRoomPinkDefeatedText_RP
	ld de, ChampionsRoomPinkVictoryText_RP
	call SaveEndBattleTextPointers
	SetEvent EVENT_RP_USE_VANILLA_BATTLE_MESSAGES
	ld a, OPP_PINK
	ld [wCurOpponent], a
	ld a, 5
	ld [wTrainerNo], a
	ld a, 1
	ld [wIsTrainerBattle], a
	xor a
	ldh [hJoyHeld], a
	ld a, 16
	ld [wChampionsRoomCurScript], a
	ret

; ---------------------

GaryScriptRP5:
	ld a, [wIsInBattle]
	cp $ff
	jp z, ResetGaryScript
; we won
	xor a
	ld [wIsTrainerBattle], a
	SetEvent EVENT_RP_BEAT_CHAMPION_PINK
	ld a, $f0
	ld [wJoyIgnore], a
	ld a, 7
	ldh [hSpriteIndexOrTextID], a
	call GaryScript_f0JoyIgnoreDisplayTextffJoyIgnore
; flash, kill Pink
    call GBFadeOutToWhite
    call GBFadeInFromWhite
	ld a, 8
	ldh [hSpriteIndexOrTextID], a
	call GaryScript_f0JoyIgnoreDisplayTextffJoyIgnore
    call GBFadeOutToWhite
    call GBFadeInFromWhite
    call GBFadeOutToBlack
	call StopMusic
    ld c, 80
    call DelayFrames
	ld c, BANK(SFX_Push_Boulder_1) ; SFX_Push_Boulder_1 ; SFX_Collision_1
	ld a, SFX_PUSH_BOULDER ; SFX_PUSH_BOULDER ; SFX_COLLISION
	call PlayMusic
	ld a, HS_CHAMPIONS_ROOM_PINK
	ld [wMissableObjectIndex], a
	predef HideObjectExtra
	call UpdateSprites
    ld c, 120
    call DelayFrames
    call GBFadeInFromBlack
	jp ResetGaryScript

; ---------------------

GaryText3_RP:
	text_far _GaryText3_RP
	text_end

ChampionsRoomPinkDefeatedText_RP:
	text_far _ChampionsRoomPinkDefeatedText_RP
	text_end

ChampionsRoomPinkVictoryText_RP:
	text_far _ChampionsRoomPinkVictoryText_RP
	text_end

GaryTextScript4_RP:
	text_far _GaryTextScript4_RP
	text_end

GaryTextScript5_RP:
	text_far _GaryTextScript5_RP
	text_end

ChampionsRoomAndHoFStopMusic_RP::
	ld hl, wCurrentMapScriptFlags
	bit 5, [hl]
	res 5, [hl]
	ret z
	CheckEvent EVENT_ROCKET_PATH
	ret z
	CheckEvent EVENT_RP_BEAT_PINK_SIX_ISLAND
	ret z
	CheckEvent EVENT_RP_BEAT_CHAMPION_PINK
	ret z
	jp StopAllMusic
