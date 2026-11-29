PalletTown_Script:
	ld hl, wCurrentMapScriptFlags
	bit 5, [hl]
	res 5, [hl]
	call nz, PalletTownHideShowEntranceToPalletFields
	RPTextChooser PalletTown_TextPointers, PalletTown_TextPointers_Rocket
	CheckEvent EVENT_GOT_POKEBALLS_FROM_OAK
	jr z, .next
	SetEvent EVENT_PALLET_AFTER_GETTING_POKEBALLS
.next
	call EnableAutoTextBoxDrawing
	ld hl, PalletTown_ScriptPointers
	ld a, [wPalletTownCurScript]
	jp CallFunctionInTable

PalletTown_ScriptPointers:
	dw PalletTownScript0
	dw PalletTownScript1
	dw PalletTownScript2
	dw PalletTownScript3
	dw PalletTownScript4
	dw PalletTownScript5
	dw PalletTownScript6
	dw PalletTownScript7
	dw PalletTownScript8
	dw PalletTownScript9
	dw PalletTownScript10 ; new, for debugging

PalletTownScript0:
; new for Pallet Fields
	ld hl, PalletTown_Coordinates_NoGrassEncounters
	call ArePlayerCoordsInArray ; sets carry if the coordinates are in the array, clears carry if not
	jr c, .noEncounters
.yesEncounters
	ld hl, wd72e
	res 4, [hl]
	jr .postSettingEncounters
.noEncounters
	ld hl, wd72e
	set 4, [hl]
.postSettingEncounters
; BTV
IF DEF(_DEBUG) ; new
	call DebugPressedOrHeldB
	ret nz
ENDC
	CheckEvent EVENT_FOLLOWED_OAK_INTO_LAB
	ret nz
	ld a, [wYCoord]
	cp 0 ; is player at north exit?
	ret nz
	ResetEvent EVENT_PLAYER_AT_RIGHT_EXIT_TO_PALLET_TOWN
	ld a, [wXCoord]
	cp 10
	jr z, .asm_18e40
	SetEventReuseHL EVENT_PLAYER_AT_RIGHT_EXIT_TO_PALLET_TOWN
.asm_18e40
	xor a
	ldh [hJoyHeld], a
	ld a, $ff
	ld [wJoyIgnore], a
	ld a, PLAYER_DIR_UP
	ld [wPlayerMovingDirection], a
	call StopAllMusic
	ld a, BANK(Music_MeetProfOak)
	ld c, a
	ld a, MUSIC_MEET_PROF_OAK ; "oak appears" music
	call PlayMusic
	SetEvent EVENT_OAK_APPEARED_IN_PALLET
; trigger the next script
	ld a, 1
	ld [wPalletTownCurScript], a
	ret

PalletTown_Coordinates_NoGrassEncounters:
	dbmapcoord 10,  0
	dbmapcoord 11,  0
	dbmapcoord 10,  1
	dbmapcoord 11,  1
	dbmapcoord 10,  2
	dbmapcoord 11,  2
	db -1 ; end

PalletTownScript1:
	ld a, ~(A_BUTTON | B_BUTTON)
	ld [wJoyIgnore], a
	xor a
	ld [wcf0d], a
	ld a, 1
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
	ld a, $FF
	ld [wJoyIgnore], a
	ld hl, wSprite01StateData2MapY
	ld a, 8
	ld [hli], a ; SPRITESTATEDATA2_MAPY
	ld a, 14
	ld [hl], a ; SPRITESTATEDATA2_MAPX
	ld a, HS_PALLET_TOWN_OAK
	ld [wMissableObjectIndex], a
	predef ShowObject

	; trigger the next script
	ld a, $2
	ld [wSprite01StateData1MovementStatus], a
	ld a, SPRITE_FACING_UP
	ld [wSprite01StateData1FacingDirection], a
	ld a, 2
	ld [wPalletTownCurScript], a
	ret

PalletTownScript2:
	call Delay3
	ld a, 0
	ld [wYCoord], a
	ld a, 1
	ldh [hNPCPlayerRelativePosPerspective], a
	ld a, 1
	swap a
	ldh [hNPCSpriteOffset], a
	predef CalcPositionOfPlayerRelativeToNPC
	ld hl, hNPCPlayerYDistance
	dec [hl]
	predef FindPathToPlayer ; load Oak's movement into wNPCMovementDirections2
	ld de, wNPCMovementDirections2
	ld a, 1 ; oak
	ldh [hSpriteIndex], a
	call MoveSprite

	; trigger the next script
	ld a, 3
	ld [wPalletTownCurScript], a
	ret

PalletTownScript3:
	ld a, [wd730]
	bit 0, a
	ret nz
	ld a, ~(A_BUTTON | B_BUTTON)
	ld [wJoyIgnore], a
	ld a, 1
	ld [wcf0d], a
	ld a, $2
	ld [wSprite01StateData1MovementStatus], a
	ld a, SPRITE_FACING_UP
	ld [wSprite01StateData1FacingDirection], a
	ld a, 1
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
; oak faces the horizontally adjacent patch of grass to face pikachu
	ld a, $FF
	ld [wJoyIgnore], a
	ld a, $2
	ld [wSprite01StateData1MovementStatus], a
	CheckEvent EVENT_PLAYER_AT_RIGHT_EXIT_TO_PALLET_TOWN
	ld a, SPRITE_FACING_RIGHT
	jr z, .asm_18f01
	ld a, SPRITE_FACING_LEFT
.asm_18f01
	ld [wSprite01StateData1FacingDirection], a
; new for Pallet Fields
	ld hl, wd72e
	res 4, [hl]
; BTV
; trigger the next script
	ld a, 4
	ld [wPalletTownCurScript], a
	ret

PalletTownScript4:
	; start the pikachu battle
	ld a, ~(A_BUTTON | B_BUTTON)
	ld [wJoyIgnore], a
	xor a
	ld [wListScrollOffset], a
	ld a, BATTLE_TYPE_PIKACHU
	ld [wBattleType], a
	ld a, STARTER_PIKACHU
	ld [wCurOpponent], a
	ld a, 5
	ld [wCurEnemyLVL], a

	; new, rolls for shiny
	callfar RollForShiny
	ld a, [wOpponentMonShiny]
	ld [wShinyStarterPikachu], a

	; trigger the next script
	ld a, 5
	ld [wPalletTownCurScript], a
	ret

PalletTownScript5:
	ld a, $2
	ld [wcf0d], a
	ld a, $1
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
	ld a, $2
	ld [wSprite01StateData1MovementStatus], a
	ld a, SPRITE_FACING_UP
	ld [wSprite01StateData1FacingDirection], a
	ld a, 10 ; edited because Dark Guide and Pallet Fields
	ldh [hSpriteIndexOrTextID], a
	call DisplayTextID
	ld a, $ff
	ld [wJoyIgnore], a

	; trigger the next script
	ld a, 6
	ld [wPalletTownCurScript], a
	ret

PalletTownScript6:
	xor a
	ld [wSpritePlayerStateData1FacingDirection], a
	ld a, $1
	ld [wSpriteIndex], a
	xor a
	ld [wNPCMovementScriptFunctionNum], a
	ld a, 1
	ld [wNPCMovementScriptPointerTableNum], a
	ldh a, [hLoadedROMBank]
	ld [wNPCMovementScriptBank], a

	; trigger the next script
	ld a, 7
	ld [wPalletTownCurScript], a
	ret

PalletTownScript7:
	ld a, [wNPCMovementScriptPointerTableNum]
	and a ; is the movement script over?
	ret nz

	; trigger the next script
	ld a, 8
	ld [wPalletTownCurScript], a
	ret

PalletTownScript8:
; new for Pallet Fields
	ld hl, PalletTown_Coordinates_NoGrassEncounters
	call ArePlayerCoordsInArray ; sets carry if the coordinates are in the array, clears carry if not
	jr c, .noEncounters
.yesEncounters
	ld hl, wd72e
	res 4, [hl]
	jr .postSettingEncounters
.noEncounters
	ld hl, wd72e
	set 4, [hl]
.postSettingEncounters
; BTV
	CheckEvent EVENT_DAISY_WALKING
	jr nz, .next
	CheckBothEventsSet EVENT_GOT_TOWN_MAP, EVENT_ENTERED_BLUES_HOUSE, 1
	jr nz, .next
	SetEvent EVENT_DAISY_WALKING
	ld a, HS_DAISY_SITTING
	ld [wMissableObjectIndex], a
	predef HideObject
	ld a, HS_DAISY_WALKING
	ld [wMissableObjectIndex], a
	predef_jump ShowObject
.next
	CheckEvent EVENT_GOT_POKEBALLS_FROM_OAK
	ret z
	SetEvent EVENT_PALLET_AFTER_GETTING_POKEBALLS_2
PalletTownScript9:
	ret

PalletTown_TextPointers:
	dw PalletTownText1
	dw PalletTownText2
	dw PalletTownText3
	dw PalletTownTextDarkGuide ; can't be bothered to rename everything lol
	; signs
	dw PalletTownText4
	dw PalletTownText5
	dw PalletTownText6
	dw PalletTownText7
	dw PalletTownSignText_PalletFieldsGate ; 9, new
	; scripts
	dw PalletTownText8 ; 10

PalletTown_TextPointers_Rocket:
	dw PalletTownText1 ; Oak, unused
	dw GenericNPCText_RocketPath
	dw GenericNPCText_RocketPath
	dw PalletTownTextDarkGuide_RP
	; signs
	dw PalletTownText4
	dw PalletTownText5
	dw PalletTownText6
	dw PalletTownText7
	dw PalletTownSignText_PalletFieldsGate

PalletTownText1:
	text_asm
	ld a, [wcf0d]
	and a
	jr nz, .next
	ld a, 1
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	ld hl, OakAppearsText
	jr .done
.next
	dec a
	jr nz, .asm_18fd3
	ld hl, OakWalksUpText
	jr .done

.asm_18fd3
	ld hl, PalletTownText_19002
.done
	call PrintText
	jp TextScriptEnd

OakAppearsText:
	text_far _OakAppearsText
	text_asm
	ld c, 10
	call DelayFrames
	ld a, PLAYER_DIR_DOWN
	ld [wPlayerMovingDirection], a
	ld a, 0
	ld [wEmotionBubbleSpriteIndex], a ; player's sprite
	ld a, EXCLAMATION_BUBBLE
	ld [wWhichEmotionBubble], a
	predef EmotionBubble
	jp TextScriptEnd

OakWalksUpText:
	text_far _OakWalksUpText
	text_end

PalletTownText_19002:
	text_far _OakWhewText
	text_end

PalletTownText8:
	text_far _OakGrassText
	text_end

PalletTownText2: ; girl
	text_far _PalletTownText2
	text_end

PalletTownScript10: ; new, for debugging
	ld a, SEVII_ONE_ISLAND_DOCK
	ld [wd72d], a
	ld c, 20
	call DelayFrames
	ld hl, wd732
	res 1, [hl]
	ld a, [wDefaultMap]
	ld [wDestinationMap], a
	ld a, SEVII_ONE_ISLAND_CITY
	ld [wLastMap], a
	call GBFadeOutToBlack
	SetEvent EVENT_PERFORMING_SEVII_KANTO_SPECIAL_WARP
	callfar SpecialWarpIn
	ld c, 20
	call DelayFrames
	SetEvent EVENT_IN_SEVII
	ld a, 1
	ld [wOriginallyInKantoOrSevii], a ; 0=Kanto, 1=Sevii
	ld a, 0
	ld [wPalletTownCurScript], a
	jpfar SpecialEnterMap

PalletTownText3: ; fat man
	text_far _PalletTownText3
	text_end

PalletTownText4: ; sign by lab
	text_far _PalletTownText4
	text_end

PalletTownText5: ; sign by fence
IF DEF(_DEBUG)
	text_asm
	ld a, 239
	inc a
	ld [wWhichPewterGuy], a
	ld hl, PalletTownText_502b
	call PrintText
	jp TextScriptEnd

PalletTownText_502b:
	text_decimal wWhichPewterGuy, 1, 3
	text "bit"
	done
ELSE
	text_far _PalletTownText5
	text_end
ENDC

PalletTownText6: ; sign by Red's house
	text_asm
	ld hl, PalletTownText6b
	call PrintText
IF DEF(_DEBUG)
	ld a, 10
	ld [wPalletTownCurScript], a
ENDC
	jp TextScriptEnd

PalletTownText6b:
	text_far _PalletTownText6
	text_end

PalletTownText7: ; sign by Blue's house ; edited
	text_asm
	ld hl, PalletTownText7b
	call PrintText
IF DEF(_DEBUG)
	SetEvent EVENT_ROCKET_PATH
	call DisablePikachuOverworldSpriteDrawing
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
	ld a, HS_OBSIDIAN_WAREHOUSE_FINAL_BLUE
	ld [wMissableObjectIndex], a
	predef ShowObjectExtra
	ld a, HS_OBSIDIAN_WAREHOUSE_FINAL_GIOVANNI
	ld [wMissableObjectIndex], a
	predef HideObjectExtra
	ld a, HS_HALL_OF_FAME_BLUE
	ld [wMissableObjectIndex], a
	predef HideObjectExtra
	ld a, 4
	ld [wLevelCapOption], a ; NONE
ENDC
	jp TextScriptEnd

PalletTownText7b:
	text_far _PalletTownText7
	text_end

; new ----------------------

PalletTownTextDarkGuide:
	text_asm
	CheckEvent EVENT_ALREADY_SPOKEN_WITH_DARK_GUIDE
	ld hl, DarkGuideHints_IntroShort
	jr nz, .continueIntro
; first time speaking with Dark Guide
	SetEvent EVENT_ALREADY_SPOKEN_WITH_DARK_GUIDE
	ld hl, DarkGuideHints_Intro
.continueIntro
	call PrintText
	xor a
	ld [wCurrentMenuItem], a
	ld [wListScrollOffset], a
.kindaLoop
	ld hl, DarkGuideHints_Question
	call PrintText
	ld hl, DarkGuideHintList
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
	jr c, .kindaExit
	ld hl, TextPointers_Hints
	ld a, [wcf91]
	sub DARKGUIDE_HINT_1
	add a
	ld d, $0
	ld e, a
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call PrintText
	jr .kindaLoop
.kindaExit
	xor a
	ld [wListScrollOffset], a
	ld hl, DarkGuideHints_Outro
	call PrintText
	jp TextScriptEnd

DarkGuideHintList:
	db 12 ; #
	db DARKGUIDE_HINT_1
	db DARKGUIDE_HINT_2
	db DARKGUIDE_HINT_3
	db DARKGUIDE_HINT_4
	db DARKGUIDE_HINT_5
	db DARKGUIDE_HINT_6
	db DARKGUIDE_HINT_7
	db DARKGUIDE_HINT_8
	db DARKGUIDE_HINT_9
	db DARKGUIDE_HINT_10
	db DARKGUIDE_HINT_11
	db DARKGUIDE_HINT_12
	db -1 ; end

DarkGuideHints_Intro:
	text_far _DarkGuideHints_Intro
	text_end

DarkGuideHints_IntroShort:
	text_far _DarkGuideHints_IntroShort
	text_end

DarkGuideHints_Question:
	text_far _DarkGuideHints_Question
	text_end

DarkGuideHints_Outro:
	text_far _DarkGuideHints_Outro
	text_end

TextPointers_Hints:
	dw DarkGuideHints_Hint1
	dw DarkGuideHints_Hint2
	dw DarkGuideHints_Hint3
	dw DarkGuideHints_Hint4
	dw DarkGuideHints_Hint5
	dw DarkGuideHints_Hint6
	dw DarkGuideHints_Hint7
	dw DarkGuideHints_Hint8
	dw DarkGuideHints_Hint9
	dw DarkGuideHints_Hint10
	dw DarkGuideHints_Hint11
	dw DarkGuideHints_Hint12

WantMoreDetails:
	ld hl, WantMoreDetailsText
	call PrintText
	call YesNoChoice
	ld a, [wCurrentMenuItem]
	and a
	ret

WantExplicitSolution:
	ld hl, WantExplicitSolutionText
	call PrintText
	call YesNoChoice
	ld a, [wCurrentMenuItem]
	and a
	ret

WantMoreDetailsText:
	text_far _WantMoreDetailsText
	text_end

WantExplicitSolutionText:
	text_far _WantExplicitSolutionText
	text_end

; -------

DarkGuideHints_Hint1:
	text_asm
	ld hl, DarkGuideHints_Hint1_Base
	call PrintText
	call WantMoreDetails
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint1_Details
	call PrintText
	call WantExplicitSolution
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint1_Solution
	call PrintText
.doneExplaining
	jp TextScriptEnd

DarkGuideHints_Hint1_Base:
	text_far _DarkGuideHints_Hint1_Base
	text_end

DarkGuideHints_Hint1_Details:
	text_far _DarkGuideHints_Hint1_Details
	text_end

DarkGuideHints_Hint1_Solution:
	text_far _DarkGuideHints_Hint1_Solution
	text_end

; -------

DarkGuideHints_Hint2:
	text_asm
	ld hl, DarkGuideHints_Hint2_Base
	call PrintText
	call WantMoreDetails
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint2_Details
	call PrintText
	call WantExplicitSolution
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint2_Solution
	call PrintText
.doneExplaining
	jp TextScriptEnd

DarkGuideHints_Hint2_Base:
	text_far _DarkGuideHints_Hint2_Base
	text_end

DarkGuideHints_Hint2_Details:
	text_far _DarkGuideHints_Hint2_Details
	text_end

DarkGuideHints_Hint2_Solution:
	text_far _DarkGuideHints_Hint2_Solution
	text_end

; -------

DarkGuideHints_Hint3:
	text_asm
	ld hl, DarkGuideHints_Hint3_Base
	call PrintText
	call WantMoreDetails
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint3_Details
	call PrintText
	call WantExplicitSolution
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint3_Solution
	call PrintText
.doneExplaining
	jp TextScriptEnd

DarkGuideHints_Hint3_Base:
	text_far _DarkGuideHints_Hint3_Base
	text_end

DarkGuideHints_Hint3_Details:
	text_far _DarkGuideHints_Hint3_Details
	text_end

DarkGuideHints_Hint3_Solution:
	text_far _DarkGuideHints_Hint3_Solution
	text_end

; -------

DarkGuideHints_Hint4:
	text_asm
	ld hl, DarkGuideHints_Hint4_Base
	call PrintText
	call WantMoreDetails
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint4_Details
	call PrintText
	call WantExplicitSolution
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint4_Solution
	call PrintText
.doneExplaining
	jp TextScriptEnd

DarkGuideHints_Hint4_Base:
	text_far _DarkGuideHints_Hint4_Base
	text_end

DarkGuideHints_Hint4_Details:
	text_far _DarkGuideHints_Hint4_Details
	text_end

DarkGuideHints_Hint4_Solution:
	text_far _DarkGuideHints_Hint4_Solution
	text_end

; -------

DarkGuideHints_Hint5:
	text_asm
	ld hl, DarkGuideHints_Hint5_Base
	call PrintText
	call WantMoreDetails
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint5_Details
	call PrintText
	call WantExplicitSolution
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint5_Solution
	call PrintText
.doneExplaining
	jp TextScriptEnd

DarkGuideHints_Hint5_Base:
	text_far _DarkGuideHints_Hint5_Base
	text_end

DarkGuideHints_Hint5_Details:
	text_far _DarkGuideHints_Hint5_Details
	text_end

DarkGuideHints_Hint5_Solution:
	text_far _DarkGuideHints_Hint5_Solution
	text_end

; -------

DarkGuideHints_Hint6:
	text_asm
	ld hl, DarkGuideHints_Hint6_Base
	call PrintText
	call WantMoreDetails
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint6_Details
	call PrintText
	call WantExplicitSolution
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint6_Solution
	call PrintText
.doneExplaining
	jp TextScriptEnd

DarkGuideHints_Hint6_Base:
	text_far _DarkGuideHints_Hint6_Base
	text_end

DarkGuideHints_Hint6_Details:
	text_far _DarkGuideHints_Hint6_Details
	text_end

DarkGuideHints_Hint6_Solution:
	text_far _DarkGuideHints_Hint6_Solution
	text_end

; -------

DarkGuideHints_Hint7:
	text_asm
	ld hl, DarkGuideHints_Hint7_Base
	call PrintText
	call WantMoreDetails
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint7_Details
	call PrintText
	call WantExplicitSolution
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint7_Solution
	call PrintText
.doneExplaining
	jp TextScriptEnd

DarkGuideHints_Hint7_Base:
	text_far _DarkGuideHints_Hint7_Base
	text_end

DarkGuideHints_Hint7_Details:
	text_far _DarkGuideHints_Hint7_Details
	text_end

DarkGuideHints_Hint7_Solution:
	text_far _DarkGuideHints_Hint7_Solution
	text_end

; -------

DarkGuideHints_Hint8:
	text_asm
	ld hl, DarkGuideHints_Hint8_Base
	call PrintText
	call WantMoreDetails
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint8_Details
	call PrintText
	call WantExplicitSolution
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint8_Solution
	call PrintText
.doneExplaining
	jp TextScriptEnd

DarkGuideHints_Hint8_Base:
	text_far _DarkGuideHints_Hint8_Base
	text_end

DarkGuideHints_Hint8_Details:
	text_far _DarkGuideHints_Hint8_Details
	text_end

DarkGuideHints_Hint8_Solution:
	text_far _DarkGuideHints_Hint8_Solution
	text_end

; -------

DarkGuideHints_Hint9:
	text_asm
	ld hl, DarkGuideHints_Hint9_Base
	call PrintText
	call WantMoreDetails
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint9_Details
	call PrintText
	call WantExplicitSolution
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint9_Solution
	call PrintText
.doneExplaining
	jp TextScriptEnd

DarkGuideHints_Hint9_Base:
	text_far _DarkGuideHints_Hint9_Base
	text_end

DarkGuideHints_Hint9_Details:
	text_far _DarkGuideHints_Hint9_Details
	text_end

DarkGuideHints_Hint9_Solution:
	text_far _DarkGuideHints_Hint9_Solution
	text_end

; -------

DarkGuideHints_Hint10:
	text_asm
	ld hl, DarkGuideHints_Hint10_Base
	call PrintText
	call WantMoreDetails
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint10_Details
	call PrintText
	call WantExplicitSolution
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint10_Solution
	call PrintText
.doneExplaining
	jp TextScriptEnd

DarkGuideHints_Hint10_Base:
	text_far _DarkGuideHints_Hint10_Base
	text_end

DarkGuideHints_Hint10_Details:
	text_far _DarkGuideHints_Hint10_Details
	text_end

DarkGuideHints_Hint10_Solution:
	text_far _DarkGuideHints_Hint10_Solution
	text_end

; -------

DarkGuideHints_Hint11:
	text_asm
	ld hl, DarkGuideHints_Hint11_Base
	call PrintText
	call WantMoreDetails
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint11_Details
	call PrintText
	call WantExplicitSolution
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint11_Solution
	call PrintText
.doneExplaining
	jp TextScriptEnd

DarkGuideHints_Hint11_Base:
	text_far _DarkGuideHints_Hint11_Base
	text_end

DarkGuideHints_Hint11_Details:
	text_far _DarkGuideHints_Hint11_Details
	text_end

DarkGuideHints_Hint11_Solution:
	text_far _DarkGuideHints_Hint11_Solution
	text_end

; -------

DarkGuideHints_Hint12:
	text_asm
	ld hl, DarkGuideHints_Hint12_Base
	call PrintText
	call WantMoreDetails
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint12_Details
	call PrintText
	call WantExplicitSolution
	jr nz, .doneExplaining
	ld hl, DarkGuideHints_Hint12_Solution
	call PrintText
.doneExplaining
	jp TextScriptEnd

DarkGuideHints_Hint12_Base:
	text_far _DarkGuideHints_Hint12_Base
	text_end

DarkGuideHints_Hint12_Details:
	text_far _DarkGuideHints_Hint12_Details
	text_end

DarkGuideHints_Hint12_Solution:
	text_far _DarkGuideHints_Hint12_Solution
	text_end

; new for Pallet Fields ======================

PalletTownSignText_PalletFieldsGate:
	text_asm
	CheckEvent EVENT_OPENED_PALLET_FIELDS
	ld hl, PalletTownSignText_PalletFieldsGate_Opened
	jr nz, .printAndEnd
	CheckEvent EVENT_CAN_OPEN_PALLET_FIELDS
	ld hl, PalletTownSignText_PalletFieldsGate_CannotOpen
	jr z, .printAndEnd
; let's open the Pallet Fields!
	SetEvent EVENT_OPENED_PALLET_FIELDS
	ld hl, PalletTownSignText_PalletFieldsGate_Open1
	call PrintText
	ld a, SFX_GET_ITEM_2
	call PlaySound
	call PalletTownHideShowEntranceToPalletFields
	ld hl, PalletTownSignText_PalletFieldsGate_Open2
.printAndEnd
	call PrintText
	jp TextScriptEnd

PalletTownSignText_PalletFieldsGate_Opened:
	text_far _PalletTownSignText_PalletFieldsGate_Opened
	text_end

PalletTownSignText_PalletFieldsGate_CannotOpen:
	text_far _PalletTownSignText_PalletFieldsGate_CannotOpen
	text_end

PalletTownSignText_PalletFieldsGate_Open1:
	text_far _PalletTownSignText_PalletFieldsGate_Open1
	text_end

PalletTownSignText_PalletFieldsGate_Open2:
	text_far _PalletTownSignText_PalletFieldsGate_Open2
	text_end

PalletTownHideShowEntranceToPalletFields:
	CheckEvent EVENT_OPENED_PALLET_FIELDS
	jr nz, .fieldsOpen	; if yes, fence open
	ld a, 77			; full-fence block ID
	jr .replaceBlock
.fieldsOpen
	ld a, 230			; semi-open fence entrance block ID
.replaceBlock
	ld [wNewTileBlockID], a
	lb bc, 6, 9 ; Y and X coordinates - opposite as usual
	predef_jump ReplaceTileBlock

; new for RP =================================

PalletTownTextDarkGuide_RP:
	text_asm
	CheckEvent EVENT_SEVII_TICKET_UNLOCKED_UP_TO_8
	ld hl, PalletTownTextDarkGuide_RP_After
	jr nz, .printAndEnd
; first time
	SetEvent EVENT_SEVII_TICKET_UNLOCKED_UP_TO_8
	ld hl, PalletTownTextDarkGuide_RP_Before
	call PrintText
	ld hl, PalletTownTextDarkGuide_RP_GetTicket
.printAndEnd
	call PrintText
	jp TextScriptEnd

PalletTownTextDarkGuide_RP_Before:
	text_far _PalletTownTextDarkGuide_RP_Before
	text_end

PalletTownTextDarkGuide_RP_GetTicket:
	text_far _PalletTownTextDarkGuide_RP_GetTicket
	sound_get_key_item
	text_end

PalletTownTextDarkGuide_RP_After:
	text_far _PalletTownTextDarkGuide_RP_After
	text_end
