Route24_Script:
	RPTextChooser Route24_TextPointers, Route24_TextPointers_Rocket
	call EnableAutoTextBoxDrawing
	ld hl, Route24TrainerHeaders
	ld de, Route24_ScriptPointers
	ld a, [wCurMapScript] ; edited
	call ExecuteCurMapScriptInTable
	ld [wCurMapScript], a ; edited
	ret

Route24Script_513c0:
	xor a
	ld [wJoyIgnore], a
	ld [wCurMapScript], a
	ret

Route24_ScriptPointers:
	dw Route24Script0
	dw DisplayEnemyTrainerTextAndStartBattle
	dw EndTrainerBattle
	dw Route24Script3
	dw Route24Script4
	dw Route24Script5 ; new, wait for pushing player down done
	dw Route24Script6 ; new, to make the transition cooler

Route24Script0:
IF DEF(_DEBUG) ; new
	call DebugPressedOrHeldB
	jp nz, CheckFightingMapTrainers
ENDC
	CheckEvent EVENT_BEAT_ROUTE24_ROCKET ; edited, was EVENT_GOT_NUGGET
	jp nz, CheckFightingMapTrainers
	CheckEvent EVENT_ROCKET_PATH ; new
	jp nz, CheckFightingMapTrainers
	ld hl, CoordsData_FrontOfNuggetRocket
	call ArePlayerCoordsInArray
	jp nc, CheckFightingMapTrainers
; we are in front of Nugget Rocket and we didn't get the Nugget yet
	xor a
	ldh [hJoyHeld], a
	ld a, $1
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
	CheckAndResetEvent EVENT_NUGGET_REWARD_AVAILABLE ; TBE?
	ret z
	ld a, D_DOWN
	ld [wSimulatedJoypadStatesEnd], a
	ld a, $1
	ld [wSimulatedJoypadStatesIndex], a
	call StartSimulatingJoypadStates
	ld a, $4
	ld [wCurMapScript], a
	ret

CoordsData_FrontOfNuggetRocket:
	dbmapcoord 10, 15
	db -1 ; end

Route24Script4:
	ld a, [wSimulatedJoypadStatesIndex]
	and a
	ret nz
	call Delay3
	ld a, $0
	ld [wCurMapScript], a
	ret

Route24Script3:
	ld a, [wIsInBattle]
	cp $ff
	jp z, Route24Script_513c0
	call UpdateSprites
	ld a, $f0
	ld [wJoyIgnore], a
	SetEvent EVENT_BEAT_ROUTE24_ROCKET
	ld a, $1
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
	xor a
	ld [wJoyIgnore], a
	ld a, $0
	ld [wCurMapScript], a
	ret

Route24_TextPointers:
	dw Route24Text1
	dw Route24Text2
	dw Route24Text3
	dw Route24Text4
	dw Route24Text5
	dw Route24Text6
	dw Route24Text7
	dw PickUpItemText_TM_REFLECT
	dw PickUpItemText ; new, LINK_CABLE
	dw Route24Text8
	dw Route24Text_FirstQuest ; 11

Route24_TextPointers_Rocket:
	dw Route24Text1
	dw Route24Text2
	dw Route24Text3
	dw Route24Text4
	dw Route24Text5
	dw Route24Text6
	dw Route24Text7
	dw PickUpItemText_TM_REFLECT
	dw PickUpItemText
	dw Route24Text8_RP
	dw Route24Text_FirstQuest ; 11

Route24TrainerHeaders:
	def_trainers 2
Route24TrainerHeader0:
	trainer EVENT_BEAT_ROUTE_24_TRAINER_0, 4, Route24BattleText1, Route24EndBattleText1, Route24AfterBattleText1
Route24TrainerHeader1:
	trainer EVENT_BEAT_ROUTE_24_TRAINER_1, 1, Route24BattleText2, Route24EndBattleText2, Route24AfterBattleText2
Route24TrainerHeader2:
	trainer EVENT_BEAT_ROUTE_24_TRAINER_2, 1, Route24BattleText3, Route24EndBattleText3, Route24AfterBattleText3
Route24TrainerHeader3:
	trainer EVENT_BEAT_ROUTE_24_TRAINER_3, 1, Route24BattleText4, Route24EndBattleText4, Route24AfterBattleText4
Route24TrainerHeader4:
	trainer EVENT_BEAT_ROUTE_24_TRAINER_4, 1, Route24BattleText5, Route24EndBattleText5, Route24AfterBattleText5
Route24TrainerHeader5:
	trainer EVENT_BEAT_ROUTE_24_TRAINER_5, 1, Route24BattleText6, Route24EndBattleText6, Route24AfterBattleText6
	db -1 ; end

Route24Text1: ; edited
	text_asm
	CheckEvent EVENT_ROCKET_PATH
	jr z, .notRP
	CheckEvent EVENT_RP_KILLED_GIOVANNI
	ld hl, Route24Text_NewBoss
	jp nz, .printAndEnd
	CheckEvent EVENT_RP_GOT_HM01
	ld hl, Route24Text_NextQuestSummary
	jp nz, .printAndEnd
	CheckEvent EVENT_RP_RELYED_MESSAGE_CAPTAIN
	ld hl, Route24Text_FirstQuestSummary
	jp z, .printAndEnd
; message relyed to the captain, give HM CUT and tell to go to Celadon
	ld hl, Route24Text_MessageRelyed
	call PrintText
	ld hl, ReceivedHM01Text_RP
	call PrintText
	SetEvent EVENT_RP_GOT_HM01
	ld hl, Route24Text_NextQuest
	jp .printAndEnd
.notRP
	ResetEvent EVENT_NUGGET_REWARD_AVAILABLE
	CheckEvent EVENT_GOT_NUGGET
	jr z, .notGotNugget
	CheckEvent EVENT_BEAT_ROUTE24_ROCKET
	jr nz, .got_item
	jr .wannaJoin
.notGotNugget
; vanilla
	ld hl, Route24Text_CongratsBeat5Trainers
	call PrintText
	lb bc, NUGGET, 1
	call GiveItem
	jr nc, .bag_full
	SetEvent EVENT_GOT_NUGGET
	ld hl, Route24Text_PlayerReceivedNugget
	call PrintText
.wannaJoin
	ld hl, Route24Text_WannaJoinOffer1
	call PrintText
	call NoYesChoice
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .weWannaJoin
; sure?
	ld hl, Route24Text_WannaJoinOffer2 ; are you sure
	call PrintText
	call NoYesChoice
	ld a, [wCurrentMenuItem]
	and a
	jp z, .notSureIfJoinOrNot
; sure we don't wanna join
	ld hl, Route24Text_WannaJoinOffer3
	call PrintText
	ld hl, wd72d
	set 6, [hl]
	set 7, [hl]
	ld hl, Route24Text_PostVictoryDialogue
	ld de, Route24Text_PostVictoryDialogue
	call SaveEndBattleTextPointers
	ldh a, [hSpriteIndexOrTextID]
	ld [wSpriteIndex], a
	call EngageMapTrainer
	call InitBattleEnemyParameters
	xor a
	ldh [hJoyHeld], a
	ld a, $3
	ld [wCurMapScript], a
	jp TextScriptEnd
.got_item
	ld hl, Route24Text_WithYourAbility
	call PrintText
	jp TextScriptEnd
.bag_full
	SetEvent EVENT_NUGGET_REWARD_AVAILABLE
	ld hl, Route24Text_NoRoom
.printAndEnd
	call PrintText
	jp TextScriptEnd
.weWannaJoin
; sure?
	ld hl, Route24Text_WannaJoinOffer2b ; are you sure, no way out
	call PrintText
	call YesNoChoice
	ld a, [wCurrentMenuItem]
	and a
	jp nz, .notSureIfJoinOrNot
; beginning of ROCKET PATH!
	inc a ; a=1
	ld [wMuseum1FCurScript], a ; doesn't check ticket
	ld a, HS_OAKS_LAB_OAK_1
	ld [wMissableObjectIndex], a
	predef HideObject
	ld a, HS_POKEMON_TOWER_2F_RIVAL
	ld [wMissableObjectIndex], a
	predef HideObject
	ld a, HS_SEVII_FIVE_ISLAND_CITY_MONSTER_PINK
	ld [wMissableObjectIndex], a
	predef HideObjectSevii
	ld a, HS_SEVII_FIVE_ISLAND_CITY_MONSTER_ROCKET
	ld [wMissableObjectIndex], a
	predef HideObjectSevii
	ld a, HS_SEVII_FIVE_ISLAND_CITY_PINK
	ld [wMissableObjectIndex], a
	predef HideObjectSevii
	ld a, HS_ROUTE_4_SPECIAL_BIRDKEEPER
	ld [wMissableObjectIndex], a
	predef HideObject
	ld a, HS_CINNABAR_ISLAND_SPECIAL_BIRDKEEPER
	ld [wMissableObjectIndex], a
	predef ShowObjectExtra
	ld a, HS_ROUTE_10_SPECIAL_BIRDKEEPER
	ld [wMissableObjectIndex], a
	predef ShowObjectExtra
	ld a, HS_ROUTE_20_SPECIAL_BIRDKEEPER
	ld [wMissableObjectIndex], a
	predef ShowObject
	ld a, HS_POKEMON_MANSION_B1F_RIVAL
	ld [wMissableObjectIndex], a
	predef HideObjectExtra
; TBE: fade out, event music?
	ld hl, Route24Text_GreatWelcome
	call PrintText
	ld a, 6
	ld [wCurMapScript], a
	jp TextScriptEnd
.notSureIfJoinOrNot
	ld hl, Route24Text_WannaJoinOfferTakeYourTime
	call PrintText
; push player down
	ld hl, wd730
	set 7, [hl]
	ld a, D_DOWN | B_BUTTON ; edited
	ld [wSimulatedJoypadStatesEnd], a
	ld a, $1
	ld [wSimulatedJoypadStatesIndex], a
	xor a
	ld [wSpritePlayerStateData2MovementByte1], a
	ld [wOverrideSimulatedJoypadStatesMask], a
	ld a, 5
	ld [wCurMapScript], a
	jp TextScriptEnd

Route24Text_CongratsBeat5Trainers:
	text_far _Route24Text_CongratsBeat5Trainers
	sound_get_item_1
	text_far _Route24Text_FabulousPrize
	text_end

Route24Text_PlayerReceivedNugget:
	text_far _Route24Text_PlayerReceivedNugget
	sound_get_key_item
	text_promptbutton
	text_end

Route24Text_NoRoom:
	text_far _Route24Text_NoRoom
	text_end

Route24Text_WannaJoinOffer1:
	text_far _Route24Text_WannaJoinOffer1
	text_end

Route24Text_WannaJoinOffer2:
	text_far _Route24Text_WannaJoinOffer2
	text_end

Route24Text_WannaJoinOffer2b: ; new
	text_far _Route24Text_WannaJoinOffer2b
	text_end

Route24Text_WannaJoinOffer3:
	text_far _Route24Text_WannaJoinOffer3
	text_end

Route24Text_WannaJoinOfferTakeYourTime:
	text_far _Route24Text_WannaJoinOfferTakeYourTime
	text_end

Route24Text_GreatWelcome: ; new
	text_far _Route24Text_GreatWelcome
	text_end

Route24Text_FirstQuest: ; new
	text_far _Route24Text_FirstQuest
	text_end

Route24Text_FirstQuestSummary: ; new
	text_far _Route24Text_FirstQuestSummary
	text_end

Route24Text_MessageRelyed: ; new
	text_far _Route24Text_MessageRelyed
	text_end

Route24Text_NextQuest: ; new
	text_far _Route24Text_NextQuest
	text_end

Route24Text_NextQuestSummary: ; new
	text_far _Route24Text_NextQuestSummary
	text_end

ReceivedHM01Text_RP: ; new
	text_far _ReceivedHM01Text
	sound_get_key_item
	text_end

Route24Text_NewBoss: ; new
	text_far _Route24Text_NewBoss
	text_end

Route24Text_PostVictoryDialogue:
	text_far _Route24Text_PostVictoryDialogue
	text_end

Route24Text_WithYourAbility:
	text_far _Route24Text_WithYourAbility
	text_end

Route24Text2:
	text_asm
	ld hl, Route24TrainerHeader0
	call TalkToTrainer
	jp TextScriptEnd

Route24Text3:
	text_asm
	ld hl, Route24TrainerHeader1
	call TalkToTrainer
	jp TextScriptEnd

Route24Text4:
	text_asm
	ld hl, Route24TrainerHeader2
	call TalkToTrainer
	jp TextScriptEnd

Route24Text5:
	text_asm
	ld hl, Route24TrainerHeader3
	call TalkToTrainer
	jp TextScriptEnd

Route24Text6:
	text_asm
	ld hl, Route24TrainerHeader4
	call TalkToTrainer
	jp TextScriptEnd

Route24Text7:
	text_asm
	ld hl, Route24TrainerHeader5
	call TalkToTrainer
	jp TextScriptEnd

Route24BattleText1:
	text_far _Route24BattleText1
	text_end

Route24EndBattleText1:
	text_far _Route24EndBattleText1
	text_end

Route24AfterBattleText1:
	text_far _Route24AfterBattleText1
	text_end

Route24BattleText2:
	text_far _Route24BattleText2
	text_end

Route24EndBattleText2:
	text_far _Route24EndBattleText2
	text_end

Route24AfterBattleText2:
	text_far _Route24AfterBattleText2
	text_end

Route24BattleText3:
	text_far _Route24BattleText3
	text_end

Route24EndBattleText3:
	text_far _Route24EndBattleText3
	text_end

Route24AfterBattleText3:
	text_far _Route24AfterBattleText3
	text_end

Route24BattleText4:
	text_far _Route24BattleText4
	text_end

Route24EndBattleText4:
	text_far _Route24EndBattleText4
	text_end

Route24AfterBattleText4:
	text_far _Route24AfterBattleText4
	text_end

Route24BattleText5:
	text_far _Route24BattleText5
	text_end

Route24EndBattleText5:
	text_far _Route24EndBattleText5
	text_end

Route24AfterBattleText5:
	text_far _Route24AfterBattleText5
	text_end

Route24BattleText6:
	text_far _Route24BattleText6
	text_end

Route24EndBattleText6:
	text_far _Route24EndBattleText6
	text_end

Route24AfterBattleText6:
	text_far _Route24AfterBattleText6
	text_end

Route24Text8:
	text_asm
	CheckEvent EVENT_GOT_GIFT_CHARMANDER
	jr nz, .alreadyGotCharmander
	ld hl, Route24Text_515de
	call PrintText
	call YesNoChoice
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .declined
	ld a, CHARMANDER
	ld [wd11e], a
	ld [wcf91], a
	call GetMonName
	ld a, $1
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	lb bc, CHARMANDER, 15 ; edited
	call GivePokemon
	jp nc, TextScriptEnd
	ld a, [wAddedToParty]
	and a
	call z, WaitForTextScrollButtonPress
	ld a, $1
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	ld hl, Route24Text_515e3
	call PrintText
	SetEvent EVENT_GOT_GIFT_CHARMANDER
	jp TextScriptEnd
.declined
	ld hl, Route24Text_515e9
	jr .printAndEnd
.alreadyGotCharmander
	ld hl, Route24Text_515ee
.printAndEnd
	call PrintText
	jp TextScriptEnd

Route24Text8_RP: ; new for RP
	text_asm
	CheckEvent EVENT_GOT_GIFT_CHARMANDER
	jr nz, .alreadyGotCharmander
	ld hl, Route24Text_RP_BeatCharmanderGuy
	call PrintText
	ld a, CHARMANDER
	ld [wd11e], a
	ld [wcf91], a
	call GetMonName
	ld a, $1
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	SetEvent EVENT_RP_STEALING_POKEMON ; new
	lb bc, CHARMANDER, 15
	call GivePokemon
	jp nc, TextScriptEnd
	ld a, [wAddedToParty]
	and a
	call z, WaitForTextScrollButtonPress
	ld a, $1
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	SetEvent EVENT_GOT_GIFT_CHARMANDER
	jp TextScriptEnd
.alreadyGotCharmander
	ld hl, Route24Text_RP_AlreadyGotCharmander
.printAndEnd
	call PrintText
	jp TextScriptEnd

Route24Text_515de:
	text_far _Route24DamianText1
	text_end

Route24Text_515e3:
	text_far _Route24DamianText2
	text_waitbutton
	text_end

Route24Text_515e9:
	text_far _Route24DamianText3
	text_end

Route24Text_515ee:
	text_far _Route24DamianText4
	text_end

PickUpItemText_TM_REFLECT:
	text_far _PickUpItemText_TM_REFLECT
	sound_get_item_1
	text_asm
	ld a, HS_ROUTE_24_ITEM_1
	ld [wMissableObjectIndex], a
	predef HideObject
	call DisableWaitingAfterTextDisplay
	jp TextScriptEnd

; new for RP ======================================

Route24Text_RP_BeatCharmanderGuy: ; new for RP
	text_far _Route24Text_RP_BeatCharmanderGuy
	text_end

Route24Text_RP_AlreadyGotCharmander: ; new for RP
	text_far _Route24Text_RP_AlreadyGotCharmander
	text_end

Route24Script5:
	ld a, [wSimulatedJoypadStatesIndex]
	and a
	ret nz
	call Delay3
	xor a
	ld [wJoyIgnore], a
	ld [wCurMapScript], a
	ret

Route24Script6:
	call GBFadeOutToBlack

	ld a, [wWalkBikeSurfState]
	dec a
	jr nz, .continue
	callfar ItemUseReloadOverworldData
	xor a
	ld [wWalkBikeSurfState], a ; change player state to walking
	call PlayDefaultMusic ; play walking music
.continue

	SetEvent EVENT_ROCKET_PATH
	call DisablePikachuOverworldSpriteDrawing
	xor a
	ld [wPikachuHappiness], a
	ld [wPikachuMood], a
	ld a, 4
	ld [wLevelCapOption], a ; NONE

	call LoadPlayerSpriteGraphics
	call UpdateSprites
	call Delay3
	call GBFadeInFromBlack

	ld a, SFX_GET_ITEM_2
	call PlaySound
	call WaitForSoundToFinish

	ld a, 11
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
; script
	xor a
	ld [wJoyIgnore], a
	ld [wCurMapScript], a
	ret
