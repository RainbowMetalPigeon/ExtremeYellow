StartMenu_Pokedex::
; new, for the Attackdex
	ld hl, PokedexOrAttackdex
	call PrintText
	call PokedexAttackdexChartChoice
	ld a, [wCurrentMenuItem]
	and a
	jr z, .pokedex
	cp 1
	jr z, .attackdex
	cp 2
	jr z, .typechartdex
	jr .afterDexUsage
.typechartdex
	call ShowTypeChart
	jr .afterDexUsage
.attackdex
	callfar ShowAttackdexMenu
	jr .afterDexUsage
.pokedex
; back to vanilla
	predef ShowPokedexMenu
.afterDexUsage ; new label
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	call Delay3
	call LoadGBPal
	call UpdateSprites
	jp RedisplayStartMenu

PokedexOrAttackdex:
	text_far _PokedexOrAttackdex
	text_end

StartMenu_Pokemon::
	ld a, [wPartyCount]
	and a
	jp z, RedisplayStartMenu
	xor a
	ld [wMenuItemToSwap], a
	ld [wPartyMenuTypeOrMessageID], a
	ld [wUpdateSpritesEnabled], a
	call DisplayPartyMenu
	jr .checkIfPokemonChosen
.loop
	xor a
	ld [wMenuItemToSwap], a
	ld [wPartyMenuTypeOrMessageID], a
	call GoBackToPartyMenu
.checkIfPokemonChosen
	jr nc, .chosePokemon
.exitMenu
	call GBPalWhiteOutWithDelay3
	call RestoreScreenTilesAndReloadTilePatterns
	call LoadGBPal
;	call ReloadMapData ; new, to expand tileset
	jp RedisplayStartMenu
.chosePokemon
	call SaveScreenTilesToBuffer1
	ld a, FIELD_MOVE_MON_MENU
	ld [wTextBoxID], a
	call DisplayTextBoxID ; display pokemon menu options
	ld hl, wFieldMoves
	lb bc, 2, 12 ; max menu item ID, top menu item Y
	ld e, 5
.adjustMenuVariablesLoop
	dec e
	jr z, .storeMenuVariables
	ld a, [hli]
	and a ; end of field moves?
	jr z, .storeMenuVariables
	inc b
	dec c
	dec c
	jr .adjustMenuVariablesLoop
.storeMenuVariables
	ld hl, wTopMenuItemY
	ld a, c
	ld [hli], a ; top menu item Y
	ldh a, [hFieldMoveMonMenuTopMenuItemX]
	ld [hli], a ; top menu item X
	xor a
	ld [hli], a ; current menu item ID
	inc hl
	ld a, b
	ld [hli], a ; max menu item ID
	ld a, A_BUTTON | B_BUTTON
	ld [hli], a ; menu watched keys
	xor a
	ld [hl], a
	call HandleMenuInput
	push af
	call LoadScreenTilesFromBuffer1 ; restore saved screen
	pop af
	bit BIT_B_BUTTON, a
	jp nz, .loop
; if the B button wasn't pressed
	ld a, [wMaxMenuItem]
	ld b, a
	ld a, [wCurrentMenuItem] ; menu selection
	cp b
	jp z, .exitMenu ; if the player chose Cancel
	dec b
	cp b
	jr z, .choseSwitch
	dec b
	cp b
	jp z, .choseStats
	ld c, a
	ld b, 0
	ld hl, wFieldMoves
	add hl, bc
	jp .choseOutOfBattleMove
.choseSwitch
	ld a, [wPartyCount]
	cp 2 ; is there more than one pokemon in the party?
	jp c, StartMenu_Pokemon ; if not, no switching
	call SwitchPartyMon_InitVarOrSwapData ; init [wMenuItemToSwap]
	ld a, SWAP_MONS_PARTY_MENU
	ld [wPartyMenuTypeOrMessageID], a
	call GoBackToPartyMenu
	jp .checkIfPokemonChosen
.choseStats
	call ClearSprites
	xor a ; PLAYER_PARTY_DATA
	ld [wMonDataLocation], a
	predef StatusScreen
	predef StatusScreen2
	call ReloadMapData
	jp StartMenu_Pokemon
.choseOutOfBattleMove
	push hl
	ld a, [wWhichPokemon]
	ld hl, wPartyMonNicks
	call GetPartyMonName
	pop hl
	ld a, [hl]
	dec a
	add a
	ld b, 0
	ld c, a
	ld hl, .outOfBattleMovePointers
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
;	ld a, [wObtainedBadges] ; badges obtained ; unnecessary here because of RP edits
	jp hl
.outOfBattleMovePointers
	dw .cut
	dw .fly
	dw .surf
	dw .strength
	dw .flash
	dw .dig
	dw .teleport
	dw .softboiled
	dw .dive ; new
	dw .whirlpool ; new
	dw .waterfall ; new
	dw .rocksmash ; new
	dw .rockclimb ; new
.fly ; edited, now FLY can be used without the need for a badge
	call CheckIfInOutsideLookingMap ; new code to make "open-air" maps flyable
	jr z, .canFly
.cannotFlyHere
	ld a, [wWhichPokemon]
	ld hl, wPartyMonNicks
	call GetPartyMonName
	ld hl, .cannotFlyHereText
	call PrintText
	jp .loop
.canFly
; new to prevent FLYing when we have no possible destinations: can happen only in RP before landing on One Island's ground
	CheckEvent EVENT_IN_SEVII
	jr z, .canFlyVanilla
	ld a, [wTownVisitedFlag_Sevii]
	and a
	jr nz, .canFlyVanilla
; actually we have no destinations
	ld hl, .cannotFlyYetText
	call PrintText
	jp .loop
.canFlyVanilla
; BTV
	call ChooseFlyDestination
	ld a, [wd732]
	bit 3, a ; did the player decide to fly?
	jr nz, .asm_5d4c
	call LoadFontTilePatterns
	ld hl, wd72e
	set 1, [hl]
	jp StartMenu_Pokemon
.asm_5d4c
	call Func_1510
	jp .goBackToMap
.cut
	CheckEvent EVENT_ROCKET_PATH
	jr nz, .cutOk
	ld a, [wObtainedBadges]
	bit BIT_CASCADEBADGE, a ; MISTY
	jp z, .newBadgeRequired
.cutOk
	predef UsedCut
	ld a, [wActionResultOrTookBattleTurn]
	and a
	jp z, .loop
	jp CloseTextDisplay
.surf
	CheckEvent EVENT_ROCKET_PATH
	jr nz, .surfOk
	ld a, [wObtainedBadges]
	bit BIT_SOULBADGE, a ; KOGA
	jp z, .newBadgeRequired
.surfOk
	farcall IsSurfingAllowed
	ld hl, wd728
	bit 1, [hl]
	res 1, [hl]
	jp z, .loop
	ld a, [wcf91]
	cp STARTER_PIKACHU
	jr z, .surfingPikachu
	ld a, $1
	jr .continueSurf
.surfingPikachu
	ld a, $2
.continueSurf
	ld [wd473], a
	ld a, SURFBOARD
	ld [wcf91], a
	ld [wPseudoItemID], a
	call UseItem
	ld a, [wActionResultOrTookBattleTurn]
	and a
	jr z, .reloadNormalSprite
	call GBPalWhiteOutWithDelay3
	jp .goBackToMap
.reloadNormalSprite
	xor a
	ld [wd473], a
	jp .loop
.strength
	CheckEvent EVENT_ROCKET_PATH
	jr nz, .strengthOk
	ld a, [wObtainedBadges]
	bit BIT_EARTHBADGE, a ; GIOVANNI; edited, was the BIT_RAINBOWBADGE
	jp z, .newBadgeRequired
.strengthOk
	predef PrintStrengthTxt
	call GBPalWhiteOutWithDelay3
	jp .goBackToMap
.flash
	CheckEvent EVENT_ROCKET_PATH
	jr nz, .flashOk
	ld a, [wObtainedBadges]
	bit BIT_BOULDERBADGE, a ; BROCK
	jp z, .newBadgeRequired
.flashOk
; new
	CheckEvent EVENT_IN_SEVII
	jr z, .vanilla
	ld a, [wCurMap]
	cp SEVII_ONE_ISLAND_GYM_2
	jp z, .cantDissipateMist
.vanilla
; BTV
	xor a
	ld [wMapPalOffset], a
	ld hl, .flashLightsAreaText
	call PrintText
	call GBPalWhiteOutWithDelay3
	jp .goBackToMap
.flashLightsAreaText
	text_far _FlashLightsAreaText
	text_end
.dig
	ld a, ESCAPE_ROPE
	ld [wcf91], a
	ld [wPseudoItemID], a
	call UseItem
	ld a, [wActionResultOrTookBattleTurn]
	and a
	jp z, .loop
	call GBPalWhiteOutWithDelay3
	jp .goBackToMap
.teleport
	call CheckIfInOutsideMap
	jr z, .canTeleport
	ld a, [wWhichPokemon]
	ld hl, wPartyMonNicks
	call GetPartyMonName
	ld hl, .cannotUseTeleportNowText
	call PrintText
	jp .loop
.canTeleport
	ld hl, .warpToLastPokemonCenterText
	call PrintText
	ld hl, wd732
	set 3, [hl]
	set 6, [hl]
	call Func_1510
	ld hl, wd72e
	set 1, [hl]
	res 4, [hl]
	ld c, 60
	call DelayFrames
	call GBPalWhiteOutWithDelay3
	jp .goBackToMap
.warpToLastPokemonCenterText
	text_far _WarpToLastPokemonCenterText
	text_end
.cannotUseTeleportNowText
	text_far _CannotUseTeleportNowText
	text_end
.cannotFlyHereText
	text_far _CannotFlyHereText
	text_end
.cannotFlyYetText ; new for RP
	text_far _CannotFlyYetText
	text_end
; new field moves
.dive
	CheckEvent EVENT_ROCKET_PATH
	jr nz, .diveOk
	ld a, [wObtainedBadges]
	bit BIT_RAINBOWBADGE, a ; ERIKA
	jp z, .newBadgeRequired
.diveOk
	callfar IsDivingAllowed
	ld a, [wMultipurposeTemporaryStorage2] ; 0=cannot; 1=go down; 2=go up
	dec a
	jp z, DiveUnder
	cp 1
	jp z, DiveReemerge
	ld hl, YouCannotDiveHereText
	call PrintText
	jp .loop
.whirlpool
	CheckEvent EVENT_ROCKET_PATH
	jr nz, .whirlpoolOk
	ld a, [wObtainedBadges]
    bit BIT_MARSHBADGE, a ; SABRINA
	jp z, .newBadgeRequired
.whirlpoolOk
	callfar UsedWhirlpool
	ld a, [wActionResultOrTookBattleTurn]
	and a
	jp z, .loop
	jp CloseTextDisplay
.waterfall
	CheckEvent EVENT_ROCKET_PATH
	jr nz, .waterfallOk
	ld a, [wObtainedBadges]
	bit BIT_VOLCANOBADGE, a ; BLAINE
	jp z, .newBadgeRequired
.waterfallOk
	callfar UsedWaterfall
	ld a, [wActionResultOrTookBattleTurn]
	and a
	jp z, .loop
	jp CloseTextDisplay
.rocksmash
	CheckEvent EVENT_ROCKET_PATH
	jr nz, .canUseRockSmash
	CheckEvent EVENT_BEAT_OCHRE_GYM_ORAGE
	jr nz, .canUseRockSmash
	ld hl, CannotUseRockSmashText2
	call PrintText
	call WaitForTextScrollButtonPress
	jp .loop
.canUseRockSmash
	callfar UsedRockSmash
	ld a, [wActionResultOrTookBattleTurn]
	and a
	jp z, .loop
	jp CloseTextDisplay
.rockclimb
	CheckEvent EVENT_ROCKET_PATH
	jr nz, .rockclimbOk
	ld a, [wObtainedBadges]
	bit BIT_THUNDERBADGE, a ; SURGE
	jp z, .newBadgeRequired
.rockclimbOk
	callfar UsedRockClimb
	ld a, [wActionResultOrTookBattleTurn]
	and a
	jp z, .loop
	jp CloseTextDisplay
; BTV
.softboiled
; new
	CheckEvent EVENT_SEVII_TANOBY_SOLVED_CHAMBER_3
	jr nz, .vanillaEgg
	CheckEvent EVENT_IN_SEVII
	jr z, .vanillaEgg
	ld a, [wCurMap]
	cp SEVII_TANOBY_CHAMBERS
	jr nz, .vanillaEgg
	ld a, [wXCoord]
	cp 26
	jr nz, .vanillaEgg
	ld a, [wYCoord]
	cp 11
	jr nz, .vanillaEgg
; trigger Chamber 3 event
	SetEvent EVENT_SEVII_TANOBY_SOLVED_CHAMBER_3
	ld a, 1
	ld [wCurMapScript], a
	call GBPalWhiteOutWithDelay3
	jp .goBackToMap
.vanillaEgg
; BTV
	ld hl, wPartyMon1MaxHP
	ld a, [wWhichPokemon]
	ld bc, wPartyMon2 - wPartyMon1
	call AddNTimes
	ld a, [hli]
	ldh [hDividend], a
	ld a, [hl]
	ldh [hDividend + 1], a
	ld a, 5
	ldh [hDivisor], a
	ld b, 2 ; number of bytes
	call Divide
	ld bc, wPartyMon1HP - wPartyMon1MaxHP
	add hl, bc
	ld a, [hld]
	ld b, a
	ldh a, [hQuotient + 3]
	sub b
	ld b, [hl]
	ldh a, [hQuotient + 2]
	sbc b
	jp nc, .notHealthyEnough
	ld a, [wPartyAndBillsPCSavedMenuItem]
	push af
	ld a, POTION
	ld [wcf91], a
	ld [wPseudoItemID], a
	call UseItem
	pop af
	ld [wPartyAndBillsPCSavedMenuItem], a
	jp .loop
.notHealthyEnough ; if current HP is less than 1/5 of max HP
	ld hl, .notHealthyEnoughText
	call PrintText
	jp .loop
.notHealthyEnoughText
	text_far _NotHealthyEnoughText
	text_end
.goBackToMap
	call RestoreScreenTilesAndReloadTilePatterns
;	call ReloadMapData ; new, to expand tileset
	jp CloseTextDisplay
.newBadgeRequired
	ld hl, .newBadgeRequiredText
	call PrintText
	jp .loop
.newBadgeRequiredText
	text_far _NewBadgeRequiredText
	text_end
; new
.cantDissipateMist
	ld hl, CantDissipateMistText
	call PrintText
	jp .loop

CantDissipateMistText:
	text_far _CantDissipateMistText
	text_end

CannotUseRockSmashText2:
	text_far _CannotUseRockSmashText
	text_end

; BTV

; writes a blank tile to all possible menu cursor positions on the party menu
ErasePartyMenuCursors::
	hlcoord 0, 1
	ld bc, 2 * 20 ; menu cursor positions are 2 rows apart
	ld a, 6 ; 6 menu cursor positions
.loop
	ld [hl], " "
	add hl, bc
	dec a
	jr nz, .loop
	ret

ItemMenuLoop:
	call LoadScreenTilesFromBuffer2DisableBGTransfer ; restore saved screen
	call RunDefaultPaletteCommand

StartMenu_Item::
	ld a, [wLinkState]
	dec a ; is the player in the Colosseum or Trade Centre?
	jr nz, .notInCableClubRoom
.cannotUseItemsHere ; new
	ld hl, CannotUseItemsHereText
	call PrintText
	jr .exitMenu
.notInCableClubRoom
; new
	CheckEvent EVENT_IN_SEVII
	jr z, .canUseItems
	ld a, [wCurMap]
	ld hl, MapsForbiddenBag_Sevii
	ld de, 1
	call IsInArray
	jr c, .cannotUseItemsHere
; BTV
.canUseItems
	callfar LoadStartMenuToggleTiles ; new, restore toggle banners possibly overwritten by town map / party menu
	; store item bag pointer in wListPointer (for DisplayListMenuID)
	ld hl, wListPointer
	ld [hl], LOW(wNumBagItems)
	inc hl
	ld [hl], HIGH(wNumBagItems)
	xor a
	ld [wPrintItemPrices], a
	ld a, ITEMLISTMENU
	ld [wListMenuID], a
	ld a, [wBagSavedMenuItem]
	ld [wCurrentMenuItem], a
	call DisplayListMenuID
	ld a, [wCurrentMenuItem]
	ld [wBagSavedMenuItem], a
	jr nc, .choseItem
.exitMenu
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	call LoadTextBoxTilePatterns
	call UpdateSprites
	jp RedisplayStartMenu
.choseItem
; erase menu cursor (blank each tile in front of an item name)
	ld a, " "
	ldcoord_a 5, 4
	ldcoord_a 5, 6
	ldcoord_a 5, 8
	ldcoord_a 5, 10
	call PlaceUnfilledArrowMenuCursor
	xor a
	ld [wMenuItemToSwap], a
;	ld a, [wcf91] ; removed for item description
;	cp BICYCLE
;	jp z, .useOrTossItem
;.notBicycle1
	ld a, USE_INFO_TOSS_MENU_TEMPLATE ; edited for item description
	ld [wTextBoxID], a
	call DisplayTextBoxID
	ld hl, wTopMenuItemY
	ld a, 11
	ld [hli], a ; top menu item Y
	ld a, 14
	ld [hli], a ; top menu item X
	xor a
	ld [hli], a ; current menu item ID
	inc hl
;	inc a ; a = 1 ; removed for item description
	ld a, 2 ; edited for item description
	ld [hli], a ; max menu item ID
	ld a, A_BUTTON | B_BUTTON
	ld [hli], a ; menu watched keys
	xor a
	ld [hl], a ; old menu item id
	call HandleMenuInput
	call PlaceUnfilledArrowMenuCursor
	bit BIT_B_BUTTON, a
	jr z, .useOrTossItem
	jp ItemMenuLoop
.useOrTossItem ; if the player made the choice to use or toss the item
	ld a, [wcf91]
	ld [wd11e], a
	call GetItemName
	call CopyToStringBuffer
; new, for item description
	ld a, [wCurrentMenuItem]
	cp a, 2
	jr z, .tossItem
	cp a, 1
	jp z, .infoItem
; back to vanilla
	ld a, [wcf91]
	cp BICYCLE
	jr nz, .notBicycle ; edited, for item description
	ld a, [wd732]
	bit 5, a
	jr z, .useItem_closeMenu
	ld hl, CannotGetOffHereText
	call PrintText
	jp ItemMenuLoop
.notBicycle ; edited, for item description
;	ld a, [wCurrentMenuItem]
;	and a
;	jr nz, .tossItem
;; use item
	xor a ; new, for item description
	ld [wPseudoItemID], a
	ld a, [wcf91]
	cp HM01
	jr nc, .useItem_partyMenu
	ld hl, UsableItems_CloseMenu
	ld de, 1
	call IsInArray
	jr c, .useItem_closeMenu
	ld a, [wcf91]
	ld hl, UsableItems_PartyMenu
	ld de, 1
	call IsInArray
	jr c, .useItem_partyMenu
	call UseItem
	jp ItemMenuLoop
.useItem_closeMenu
	xor a
	ld [wPseudoItemID], a
	call UseItem
	ld a, [wActionResultOrTookBattleTurn]
	and a
	jp z, ItemMenuLoop
	jp CloseStartMenu
.useItem_partyMenu
	ld a, [wUpdateSpritesEnabled]
	push af
	call UseItem
	ld a, [wActionResultOrTookBattleTurn]
	cp $02
	jp z, .partyMenuNotDisplayed
	call GBPalWhiteOutWithDelay3
	call RestoreScreenTilesAndReloadTilePatterns
;	call ReloadMapData ; new, to expand tileset
	pop af
	ld [wUpdateSpritesEnabled], a
	jp StartMenu_Item
.partyMenuNotDisplayed
	pop af
	ld [wUpdateSpritesEnabled], a
	jp ItemMenuLoop
.tossItem
; new
	ld a, [wcf91]
	cp POKE_BALL
	jr nz, .vanillaToss
	CheckEvent EVENT_SEVII_TANOBY_SOLVED_CHAMBER_5
	jr nz, .vanillaToss
	CheckEvent EVENT_IN_SEVII
	jr z, .vanillaToss
	ld a, [wCurMap]
	cp SEVII_TANOBY_CHAMBERS
	jr nz, .vanillaToss
	ld a, [wXCoord]
	cp 50
	jr nz, .vanillaToss
	ld a, [wYCoord]
	cp 11
	jr nz, .vanillaToss
; trigger Chamber 3 event
	SetEvent EVENT_SEVII_TANOBY_SOLVED_CHAMBER_5
	ld a, 1
	ld [wCurMapScript], a
	jp CloseStartMenu
.vanillaToss
; BTV
	call IsKeyItem
	ld a, [wIsKeyItem]
	and a
	jr nz, .skipAskingQuantity
	ld a, [wcf91]
	call IsItemHM
	jr c, .skipAskingQuantity
	call DisplayChooseQuantityMenu
	inc a
	jr z, .tossZeroItems
.skipAskingQuantity
	ld hl, wNumBagItems
	call TossItem
.tossZeroItems
	jp ItemMenuLoop
; new, for item description
.infoItem
	farcall DisplayItemDescription
	jp ItemMenuLoop

CannotUseItemsHereText:
	text_far _CannotUseItemsHereText
	text_end

CannotGetOffHereText:
	text_far _CannotGetOffHereText
	text_end

MapsForbiddenBag_Sevii: ; new
	db SEVII_SIX_ISLAND_GYM_1
	db SEVII_SIX_ISLAND_GYM_2
	db SEVII_SIX_ISLAND_GYM_3
	db -1

INCLUDE "data/items/use_party.asm"

INCLUDE "data/items/use_overworld.asm"

StartMenu_TrainerInfo::
; new
	callfar CheckIfAllBirbsHaveBeenFed
	xor a
	ldh [hDownArrowBlinkCount1], a ; blinking down arrow timing value 1
	ld a, 6
	ldh [hDownArrowBlinkCount2], a ; blinking down arrow timing value 2
; BTV
	call GBPalWhiteOut
	call ClearScreen
	call UpdateSprites
	ldh a, [hTileAnimations]
	push af
	xor a
	ldh [hTileAnimations], a
; main drawing stuff
	call DrawTrainerInfo
	predef DrawBadges ; draw badges
	ld b, SET_PAL_TRAINER_CARD
	call RunPaletteCommand
	call GBPalNormal
	call LoadBirbGFXs
.continue
; to cycle through the birbs
	call AnimateBirbsInTrainerCard
	call JoypadLowSensitivity
	ldh a, [hJoy5]
	and A_BUTTON | B_BUTTON
	jr z, .continue
; new
	call GBPalWhiteOut
	call ClearScreen
	call UpdateSprites
	call DrawTrainerInfoBack
	ld b, SET_PAL_TRAINER_CARD_BACK
	call RunPaletteCommand
	call GBPalNormal
	call LoadBirbGFXs
.continue2
; to cycle through the birbs
	call AnimateBirbsInTrainerCard
	call JoypadLowSensitivity
	ldh a, [hJoy5]
	and A_BUTTON | B_BUTTON
	jr z, .continue2
; BTV
; clear and return to start menu
	call GBPalWhiteOut
	call LoadFontTilePatterns
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	call RunDefaultPaletteCommand
	call ReloadMapData
	farcall DrawStartMenu ; XXX what difference does this make?
	call LoadGBPal
	pop af
	ldh [hTileAnimations], a
	jp RedisplayStartMenu_DoNotDrawStartMenu

; loads tile patterns and draws everything except for gym leader faces / badges
DrawTrainerInfo:
; new for RP
	CheckEvent EVENT_ROCKET_PATH
	jr z, .notRP
; yes RP
	ld de, RedRocketPicFront
	lb bc, BANK(RedRocketPicFront), $01
	ld a, [wPlayerGender]
	and a
	jr z, .ContinueWithLoading
	cp a, 2
	jr z, .AreEnbyRP
	ld de, GreenRocketPicFront
	lb bc, BANK(GreenRocketPicFront), $01
	jr .ContinueWithLoading
.AreEnbyRP
	ld de, YellowRocketPicFront
	lb bc, BANK(YellowRocketPicFront), $01
	jr .ContinueWithLoading
.notRP
; BTV
	ld de, RedPicFront
	lb bc, BANK(RedPicFront), $01
	ld a, [wPlayerGender]
	and a
	jr z, .ContinueWithLoading
	cp a, 2
	jr z, .AreEnby
	ld de, GreenPicFront
	lb bc, BANK(GreenPicFront), $01
	jr .ContinueWithLoading
.AreEnby
	ld de, YellowPicFront
	lb bc, BANK(YellowPicFront), $01
.ContinueWithLoading
	predef DisplayPicCenteredOrUpperRight

	call DisableLCD
	hlcoord 0, 2
	ld a, " "
	call TrainerInfo_DrawVerticalLine
	hlcoord 1, 2
	call TrainerInfo_DrawVerticalLine
	ld hl, vChars2 tile $07
	ld de, vChars2 tile $00
	ld bc, $1c tiles
	call CopyData
	ld hl, TrainerInfoTextBoxTileGraphics ; trainer info text box tile patterns
	ld de, vChars2 tile $77
	ld bc, 8 tiles
	push bc
	call TrainerInfo_FarCopyData
	ld hl, BlankLeaderNames
	ld de, vChars2 tile $60
	ld bc, $17 tiles
	call TrainerInfo_FarCopyData
	pop bc
	ld hl, BadgeNumbersTileGraphics  ; badge number tile patterns
	ld de, vChars1 tile $58
	call TrainerInfo_FarCopyData
	ld hl, GymLeaderFaceAndBadgeTileGraphics  ; gym leader face and badge tile patterns
	ld de, vChars2 tile $20
	ld bc, 8 * 8 tiles
	ld a, BANK(GymLeaderFaceAndBadgeTileGraphics)
	call FarCopyData
	ld hl, TextBoxGraphics
	ld de, 13 tiles
	add hl, de ; hl = colon tile pattern
	ld de, vChars1 tile $56
	ld bc, 1 tiles
	ld a, BANK(TextBoxGraphics)
	push bc
	call FarCopyData
	pop bc
	ld hl, TrainerInfoTextBoxTileGraphics tile 8  ; background tile pattern
	ld de, vChars1 tile $57
	call TrainerInfo_FarCopyData
	call EnableLCD
	ld hl, wTrainerInfoTextBoxWidthPlus1
	ld a, 18 + 1
	ld [hli], a
	dec a
	ld [hli], a
	ld [hl], 1
	hlcoord 0, 0
	call TrainerInfo_DrawTextBox
	ld hl, wTrainerInfoTextBoxWidthPlus1
	ld a, 16 + 1
	ld [hli], a
	dec a
	ld [hli], a
	ld [hl], 3
	hlcoord 1, 10
	call TrainerInfo_DrawTextBox
	hlcoord 0, 10
	ld a, $d7
	call TrainerInfo_DrawVerticalLine
	hlcoord 19, 10
	call TrainerInfo_DrawVerticalLine
	hlcoord 6, 9
	ld de, TrainerInfo_BadgesText
	call PlaceString
	hlcoord 2, 2
	ld de, TrainerInfo_NameMoneyTimeText
	call PlaceString
	hlcoord 7, 2
	ld de, wPlayerName
	call PlaceString
	hlcoord 8, 4
	ld de, wPlayerMoney
	ld c, $e3
	call PrintBCDNumber
	hlcoord 7, 6 ; edited, was 9, 6
	ld de, wPlayTimeHours ; hours
	lb bc, LEFT_ALIGN | 2, 5 ; edited, was 1, 3
	call PrintNumber ; Print the c-digit, b-byte value at de.
	ld [hl], ":" ; edited, to expand tileset
	inc hl
	ld de, wPlayTimeMinutes ; minutes
	lb bc, LEADING_ZEROES | 1, 2
	jp PrintNumber

TrainerInfo_FarCopyData:
	ld a, BANK(TrainerInfoTextBoxTileGraphics)
	jp FarCopyData

TrainerInfo_NameMoneyTimeText:
	db   "NAME/"
	next "MONEY/"
	next "TIME/@"

; $76 is a circle tile
TrainerInfo_BadgesText:
	db $76,"BADGES",$76,"@"

; draws a text box on the trainer info screen
; height is always 6
; INPUT:
; hl = destination address
; [wTrainerInfoTextBoxWidthPlus1] = width
; [wTrainerInfoTextBoxWidth] = width - 1
; [wTrainerInfoTextBoxNextRowOffset] = distance from the end of a text box row to the start of the next
TrainerInfo_DrawTextBox:
	ld a, $79 ; upper left corner tile ID
	lb de, $7a, $7b ; top edge and upper right corner tile ID's
	call TrainerInfo_DrawHorizontalEdge ; draw top edge
	call TrainerInfo_NextTextBoxRow
	ld a, [wTrainerInfoTextBoxWidthPlus1]
	ld e, a
	ld d, 0
	ld c, 6 ; height of the text box
.loop
	ld [hl], $7c ; left edge tile ID
	add hl, de
	ld [hl], $78 ; right edge tile ID
	call TrainerInfo_NextTextBoxRow
	dec c
	jr nz, .loop
	ld a, $7d ; lower left corner tile ID
	lb de, $77, $7e ; bottom edge and lower right corner tile ID's

TrainerInfo_DrawHorizontalEdge:
	ld [hli], a ; place left corner tile
	ld a, [wTrainerInfoTextBoxWidth]
	ld c, a
	ld a, d
.loop
	ld [hli], a ; place edge tile
	dec c
	jr nz, .loop
	ld a, e
	ld [hl], a ; place right corner tile
	ret

TrainerInfo_NextTextBoxRow:
	ld a, [wTrainerInfoTextBoxNextRowOffset] ; distance to the start of the next row
.loop
	inc hl
	dec a
	jr nz, .loop
	ret

; draws a vertical line
; INPUT:
; hl = address of top tile in the line
; a = tile ID
TrainerInfo_DrawVerticalLine:
	ld de, SCREEN_WIDTH
	ld c, 8
.loop
	ld [hl], a
	add hl, de
	dec c
	jr nz, .loop
	ret

StartMenu_SaveReset::
	ld a, [wd72e]
	bit 6, a ; is the player using the link feature?
	jp nz, Init
	predef SaveSAV ; save the game
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	jp HoldTextDisplayOpen

StartMenu_Option::
	xor a
	ldh [hAutoBGTransferEnabled], a
	call ClearScreen
	call UpdateSprites
	callfar DisplayOptionMenu
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	call LoadTextBoxTilePatterns
	call UpdateSprites
	jp RedisplayStartMenu

SwitchPartyMon::
	call SwitchPartyMon_InitVarOrSwapData ; swap data
	ld a, [wSwappedMenuItem]
	call SwitchPartyMon_ClearGfx
	ld a, [wCurrentMenuItem]
	call SwitchPartyMon_ClearGfx
	jp RedrawPartyMenu_

SwitchPartyMon_ClearGfx:
	push af
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * 2
	call AddNTimes
	ld c, SCREEN_WIDTH * 2
	ld a, " "
.clearMonBGLoop ; clear the mon's row in the party menu
	ld [hli], a
	dec c
	jr nz, .clearMonBGLoop
	pop af
	ld hl, wShadowOAM
	ld bc, $10
	call AddNTimes
	ld de, $4
	ld c, e
.clearMonOAMLoop
	ld [hl], $a0
	add hl, de
	dec c
	jr nz, .clearMonOAMLoop
	call WaitForSoundToFinish
	ld a, SFX_SWAP
	jp PlaySound

SwitchPartyMon_InitVarOrSwapData:
; This is used to initialise [wMenuItemToSwap] and to actually swap the data.
	ld a, [wMenuItemToSwap]
	and a ; has [wMenuItemToSwap] been initialised yet?
	jr nz, .pickedMonsToSwap
; If not, initialise [wMenuItemToSwap] so that it matches the current mon.
	ld a, [wWhichPokemon]
	inc a ; [wMenuItemToSwap] counts from 1
	ld [wMenuItemToSwap], a
	ret
.pickedMonsToSwap
	xor a
	ld [wPartyMenuTypeOrMessageID], a
	ld a, [wMenuItemToSwap]
	dec a
	ld b, a
	ld a, [wCurrentMenuItem]
	ld [wSwappedMenuItem], a
	cp b ; swapping a mon with itself?
	jr nz, .swappingDifferentMons
; can't swap a mon with itself
	xor a
	ld [wMenuItemToSwap], a
	ld [wPartyMenuTypeOrMessageID], a
	ret
.swappingDifferentMons
	ld a, b
	ld [wMenuItemToSwap], a
	push hl
	push de
	ld hl, wPartySpecies
	ld d, h
	ld e, l
	ld a, [wCurrentMenuItem]
	add l
	ld l, a
	jr nc, .noCarry
	inc h
.noCarry
	ld a, [wMenuItemToSwap]
	add e
	ld e, a
	jr nc, .noCarry2
	inc d
.noCarry2
	ld a, [hl]
	ldh [hSwapTemp], a
	ld a, [de]
	ld [hl], a
	ldh a, [hSwapTemp]
	ld [de], a
	ld hl, wPartyMons
	ld bc, wPartyMon2 - wPartyMon1
	ld a, [wCurrentMenuItem]
	call AddNTimes
	push hl
	ld de, wSwitchPartyMonTempBuffer
	ld bc, wPartyMon2 - wPartyMon1
	call CopyData
	ld hl, wPartyMons
	ld bc, wPartyMon2 - wPartyMon1
	ld a, [wMenuItemToSwap]
	call AddNTimes
	pop de
	push hl
	ld bc, wPartyMon2 - wPartyMon1
	call CopyData
	pop de
	ld hl, wSwitchPartyMonTempBuffer
	ld bc, wPartyMon2 - wPartyMon1
	call CopyData
	ld hl, wPartyMonOT
	ld a, [wCurrentMenuItem]
	call SkipFixedLengthTextEntries
	push hl
	ld de, wSwitchPartyMonTempBuffer
	ld bc, NAME_LENGTH
	call CopyData
	ld hl, wPartyMonOT
	ld a, [wMenuItemToSwap]
	call SkipFixedLengthTextEntries
	pop de
	push hl
	ld bc, NAME_LENGTH
	call CopyData
	pop de
	ld hl, wSwitchPartyMonTempBuffer
	ld bc, NAME_LENGTH
	call CopyData
	ld hl, wPartyMonNicks
	ld a, [wCurrentMenuItem]
	call SkipFixedLengthTextEntries
	push hl
	ld de, wSwitchPartyMonTempBuffer
	ld bc, NAME_LENGTH
	call CopyData
	ld hl, wPartyMonNicks
	ld a, [wMenuItemToSwap]
	call SkipFixedLengthTextEntries
	pop de
	push hl
	ld bc, NAME_LENGTH
	call CopyData
	pop de
	ld hl, wSwitchPartyMonTempBuffer
	ld bc, NAME_LENGTH
	call CopyData
	ld a, [wMenuItemToSwap]
	ld [wSwappedMenuItem], a
	xor a
	ld [wMenuItemToSwap], a
	ld [wPartyMenuTypeOrMessageID], a
	pop de
	pop hl
	ret

StartMenu_PortablePC:: ; new
	SetEvent EVENT_USING_PORTABLE_PC

; next piece is to preserve the map text pointers
	ld hl, wMapTextPtr
	call SetMapTextPointer
; some maps don't allow the portable PC
	ld a, [wCurMapTileset]
	cp UNDERWATER
	jr z, .cantUseItHere
	cp SUNKEN_SHIP
	jr z, .cantUseItHere
	CheckEvent EVENT_IN_SEVII
	jr nz, .inSevii
	ld a, [wCurMap] ; we don't want to cheese the Elite4, do we?
	ld hl, MapsForbiddenPC_Kanto
	ld de, 1
	call IsInArray ; Search an array at hl for the value in a. Entry size is de bytes. Return count b and carry if found.
	jr c, .cantUseItHere
	callfar IsCurrentMapHauntedHouse_AlsoIslandAndPallet ; new
	jr z, .cantUseItHere
	jr .canUsePcHere
.inSevii
	ld a, [wCurMap] ; we don't want to cheese the Elite4, do we?
	ld hl, MapsForbiddenPC_Sevii
	ld de, 1
	call IsInArray
	jr c, .cantUseItHere
; if none of the above is met, let's open the pc and do the things
; normal stuff
.canUsePcHere
	callfar ActivatePC ; main part
	jr .done

.cantUseItHere ; no cheese!
	ld hl, CantUseThisHere
	call PrintText

.done
; next piece is to preserve the map text pointers
	push hl
	call RestoreMapTextPointer
	pop hl
; normal stuff
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	call LoadTextBoxTilePatterns
	call UpdateSprites
	push hl
	ResetEvent EVENT_USING_PORTABLE_PC
	pop hl
	jp RedisplayStartMenu

CantUseThisHere:
	text_far _CantUsePCHere
	text_end

MapsForbiddenPC_Kanto:
	db LORELEIS_ROOM
	db BRUNOS_ROOM
	db AGATHAS_ROOM
	db LANCES_ROOM
	db -1

MapsForbiddenPC_Sevii:
	db SEVII_SIX_ISLAND_GYM_1
	db SEVII_SIX_ISLAND_GYM_2
	db SEVII_SIX_ISLAND_GYM_3
	db SEVII_SEVEN_ISLAND_GYM_1
	db SEVII_SEVEN_ISLAND_GYM_2
	db SEVII_SEVEN_ISLAND_GYM_2_DIVE
	db SEVII_SEVEN_ISLAND_GYM_2_DIVE_CAVERN
	db SEVII_SEVEN_ISLAND_GYM_3
	db -1

; displays pokedex/attackdex/chart choice
PokedexAttackdexChartChoice:
	call SaveScreenTilesToBuffer1
	ld a, MENU_POKEMON_ATTACKS_CHART_EXIT
	ld [wTextBoxID], a
	call DisplayTextBoxID
	ld hl, wTopMenuItemY
	ld a, 5
	ld [hli], a ; top menu item Y
	ld a, 11 ; AAA
	ld [hli], a ; top menu item X
	xor a
	ld [hli], a ; current menu item ID
	inc hl
	ld a, 3 ; number of options - 1
	ld [hli], a ; wMaxMenuItem
	ld a, B_BUTTON | A_BUTTON
	ld [hli], a ; wMenuWatchedKeys
	xor a
	ld [hl], a ; wLastMenuItem
	call HandleMenuInput
	bit BIT_B_BUTTON, a
	jr nz, .defaultOption ; if B was pressed, assign enby
; A was pressed
	call PlaceUnfilledArrowMenuCursor
	ld a, [wCurrentMenuItem]
	jp LoadScreenTilesFromBuffer1
.defaultOption
	ld a, 3 ; number of options - 1
	ld [wCurrentMenuItem], a
	jp LoadScreenTilesFromBuffer1

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

DrawTrainerInfoBack: ; new
	ld hl, wTrainerInfoTextBoxWidthPlus1
	ld a, 18 + 1 ; width
	ld [hli], a
	dec a
	ld [hli], a
	ld [hl], 1
	hlcoord 0, 0
; actual printing
	ld a, $79 ; upper left corner tile ID
	lb de, $7a, $7b ; top edge and upper right corner tile ID's
	call TrainerInfo_DrawHorizontalEdge ; draw top edge
	call TrainerInfo_NextTextBoxRow
	ld a, [wTrainerInfoTextBoxWidthPlus1]
	ld e, a
	ld d, 0
	ld c, 16 ; 20? ; height of the text box
.loop
	ld [hl], $7c ; left edge tile ID
	add hl, de
	ld [hl], $78 ; right edge tile ID
	call TrainerInfo_NextTextBoxRow
	dec c
	jr nz, .loop
; bottom line
	ld a, $7d ; lower left corner tile ID
	lb de, $77, $7e ; bottom edge and lower right corner tile ID's
	call TrainerInfo_DrawHorizontalEdge

	hlcoord 4, 1
	ld de, TrainerInfo_MilestonesText
	call PlaceString

	CheckEvent EVENT_FLASHED_SS_TICKET
	jr z, .checkNextEvent1
	hlcoord 1, 3
	ld de, TrainerInfo_MilestonesText_SSTicket
	call PlaceString

.checkNextEvent1
	CheckEvent EVENT_GOT_COIN_CASE
	jr z, .checkNextEvent2
	hlcoord 1, 5
	ld de, TrainerInfo_MilestonesText_CoinCase
	call PlaceString
	hlcoord 13, 5
	ld de, wPlayerCoins
	ld c, 2 | LEADING_ZEROES | LEFT_ALIGN
	call PrintBCDNumber

.checkNextEvent2
	CheckEvent EVENT_ROCKET_USED_LIFT_KEY
	jr z, .checkNextEvent3
	hlcoord 1, 7
	ld de, TrainerInfo_MilestonesText_LiftKey
	call PlaceString

.checkNextEvent3
	CheckEvent EVENT_USED_CARD_KEY
	jr z, .checkNextEvent4
	hlcoord 1, 9
	ld de, TrainerInfo_MilestonesText_CardKey
	call PlaceString

.checkNextEvent4
	CheckEvent EVENT_TRAVELED_TO_SEVII_AT_LEAST_ONCE
	jr z, .checkNextEvent5
	hlcoord 1, 11
	ld de, TrainerInfo_MilestonesText_SeviiTicket
	call PlaceString
	CheckEvent EVENT_SEVII_TICKET_UNLOCKED_UP_TO_8
	ld de, TrainerInfo_MilestonesText_SeviiTicket_7
	jr nz, .completeSevii
	CheckEvent EVENT_SEVII_TICKET_UNLOCKED_UP_TO_5
	ld de, TrainerInfo_MilestonesText_SeviiTicket_5
	jr z, .checkNextEvent5
.completeSevii
	hlcoord 18, 11
	call PlaceString

.checkNextEvent5
	CheckEvent EVENT_CINNABAR_USED_SECRET_KEY
	jr z, .checkNextEvent6
	hlcoord 1, 13
	ld de, TrainerInfo_MilestonesText_SecretKey
	call PlaceString

.checkNextEvent6
; "title"
	CheckEvent EVENT_SEVII_BEAT_AT_LEAST_ONE_SHRINE_SAGE
	ret z
	hlcoord 1, 15
	ld de, TrainerInfo_MilestonesText_SeviiTrials
	call PlaceString
	hlcoord 2, 16
	ld de, TrainerInfo_ScrollsText_Base
	call PlaceString
; one by one, the seven sages
	CheckEvent EVENT_DEFEATED_SEVII_SAGE_ICHINO
	jr z, .checkSage2
	hlcoord 11, 16
	ld de, TrainerInfo_ScrollsText_1
	call PlaceString
.checkSage2
	CheckEvent EVENT_DEFEATED_SEVII_SAGE_NIUE
	jr z, .checkSage3
	hlcoord 12, 16
	ld de, TrainerInfo_ScrollsText_2
	call PlaceString
.checkSage3
	CheckEvent EVENT_DEFEATED_SEVII_SAGE_SANTRE
	jr z, .checkSage4
	hlcoord 13, 16
	ld de, TrainerInfo_ScrollsText_3
	call PlaceString
.checkSage4
	CheckEvent EVENT_DEFEATED_SEVII_SAGE_YOTTRO
	jr z, .checkSage5
	hlcoord 14, 16
	ld de, TrainerInfo_ScrollsText_4
	call PlaceString
.checkSage5
	CheckEvent EVENT_DEFEATED_SEVII_SAGE_GONQUE
	jr z, .checkSage6
	hlcoord 15, 16
	ld de, TrainerInfo_ScrollsText_5
	call PlaceString
.checkSage6
	CheckEvent EVENT_DEFEATED_SEVII_SAGE_ROKUSEI
	jr z, .checkSage7
	hlcoord 16, 16
	ld de, TrainerInfo_ScrollsText_6
	call PlaceString
.checkSage7
	CheckEvent EVENT_DEFEATED_SEVII_SAGE_NANETTE
	ret z
	hlcoord 17, 16
	ld de, TrainerInfo_ScrollsText_7
	jp PlaceString

AnimateBirbsInTrainerCard:
	CheckEvent EVENT_FED_ALL_BIRBS
	ret z
; blinking
	hlcoord  0,  0
	ld a, [hl]
	ld b, a
	ld a, $72
	cp b
	jr z, .birbFlapping
.birbResting
	ldh a, [hDownArrowBlinkCount1]
	dec a
	ldh [hDownArrowBlinkCount1], a
	ret nz
	ldh a, [hDownArrowBlinkCount2]
	dec a
	ldh [hDownArrowBlinkCount2], a
	ret nz
	ld a, $ff
	ldh [hDownArrowBlinkCount1], a
	ld a, $06
	ldh [hDownArrowBlinkCount2], a
	call PrintBirbInTrainerCard_Flap
	ret
.birbFlapping
	ldh a, [hDownArrowBlinkCount1]
	and a
	ret z
	dec a
	ldh [hDownArrowBlinkCount1], a
	ret nz
	dec a
	ldh [hDownArrowBlinkCount1], a
	ldh a, [hDownArrowBlinkCount2]
	dec a
	ldh [hDownArrowBlinkCount2], a
	ret nz
	ld a, $06
	ldh [hDownArrowBlinkCount2], a
	call PrintBirbInTrainerCard_Rest
	ret

PrintBirbInTrainerCard_Rest:
	hlcoord  0,  0
	ld [hl], $6E
	hlcoord 0, 17
	ld [hl], $6F
	hlcoord 19, 0
	ld [hl], $70
	hlcoord 19, 17
	ld [hl], $71
	ret

PrintBirbInTrainerCard_Flap:
	hlcoord  0,  0
	ld [hl], $72
	hlcoord 0, 17
	ld [hl], $73
	hlcoord 19, 0
	ld [hl], $74
	hlcoord 19, 17
	ld [hl], $75
	ret

LoadBirbGFXs:
	ld de, BirbTileRestFlipped
	ld hl, vChars2 tile $6E
	lb bc, BANK(BirbTileRest), 1
	call CopyVideoData
	ld de, BirbTileRest2Flipped
	ld hl, vChars2 tile $6F
	lb bc, BANK(BirbTileRest), 1
	call CopyVideoData
	ld de, BirbTileSeviiRest
	ld hl, vChars2 tile $70
	lb bc, BANK(BirbTileRest), 1
	call CopyVideoData
	ld de, BirbTileSeviiRest2
	ld hl, vChars2 tile $71
	lb bc, BANK(BirbTileRest), 1
	call CopyVideoData
	ld de, BirbTileFlapFlipped
	ld hl, vChars2 tile $72
	lb bc, BANK(BirbTileRest), 1
	call CopyVideoData
	ld de, BirbTileFlap2Flipped
	ld hl, vChars2 tile $73
	lb bc, BANK(BirbTileRest), 1
	call CopyVideoData
	ld de, BirbTileSeviiFlap
	ld hl, vChars2 tile $74
	lb bc, BANK(BirbTileRest), 1
	call CopyVideoData
	ld de, BirbTileSeviiFlap2
	ld hl, vChars2 tile $75
	lb bc, BANK(BirbTileRest), 1
	jp CopyVideoData

; ============================================================

; $76 is a circle tile
TrainerInfo_MilestonesText:
	db $76,"MILESTONES",$76,"@" ; TBE

TrainerInfo_ScrollsText_Base:
	db "SCROLLS: @"

TrainerInfo_ScrollsText_1:
	db $D8,"@"
TrainerInfo_ScrollsText_2:
	db $D9,"@"
TrainerInfo_ScrollsText_3:
	db $DA,"@"
TrainerInfo_ScrollsText_4:
	db $DB,"@"
TrainerInfo_ScrollsText_5:
	db $DC,"@"
TrainerInfo_ScrollsText_6:
	db $DD,"@"
TrainerInfo_ScrollsText_7:
	db $DE,"@"

; draws a vertical line
; INPUT:
; hl = address of top tile in the line
; a = tile ID
TrainerInfo_DrawVerticalLineLong:
	ld de, SCREEN_WIDTH
	ld c, SCREEN_HEIGHT
.loop
	ld [hl], a
	add hl, de
	dec c
	jr nz, .loop
	ret

TrainerInfo_MilestonesText_SSTicket:
	db $76,"S.S. TICKET@"

TrainerInfo_MilestonesText_CoinCase:
	db $76,"COIN CASE:@"

TrainerInfo_MilestonesText_LiftKey:
	db $76,"LIFT KEY@"

TrainerInfo_MilestonesText_CardKey:
	db $76,"CARD KEY@"

TrainerInfo_MilestonesText_SeviiTicket:
	db $76,"SEVII TICKET: 1-3@"
TrainerInfo_MilestonesText_SeviiTicket_5:
	db "5@"
TrainerInfo_MilestonesText_SeviiTicket_7:
	db "7@"

TrainerInfo_MilestonesText_SecretKey:
	db $76,"SECRET KEY@"

TrainerInfo_MilestonesText_SeviiTrials:
	db $76,"SEVII TRIAL@"

; =====================================================

ShowTypeChart::
	call GBPalWhiteOut
	call ClearScreen
	call UpdateSprites
	ldh a, [hTileAnimations]
	push af
	xor a
	ldh [hTileAnimations], a
; main drawing stuff
	callfar DrawTypeChartInfo ; main drawing thing
	ld b, SET_PAL_TYPE_CHART
	call RunPaletteCommand
	call GBPalNormal
	call WaitForButtonPress_NoSkip ; edited: a screen, not a dialogue close, so START-skip must not hide it
; clear and return to start menu
	xor a
	ld [wMenuWatchMovingOutOfBounds], a
	ld [wCurrentMenuItem], a
	ld [wLastMenuItem], a
	ldh [hJoy7], a
	ld [wWastedByteCD3A], a
	ld [wOverrideSimulatedJoypadStatesMask], a
	call GBPalWhiteOut
	call LoadFontTilePatterns
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	call RunDefaultPaletteCommand
	call ReloadMapData
	farcall DrawStartMenu
	call LoadGBPal
	pop af
	ldh [hTileAnimations], a
	ret

DiveUnder:
	ld a, [wWhichPokemon]
	ld hl, wPartyMonNicks
	call GetPartyMonName
;	call GBPalWhiteOutWithDelay3
;	call ClearSprites
;	call RestoreScreenTilesAndReloadTilePatterns

;	ld a, SCREEN_HEIGHT_PX
;	ldh [hWY], a
;	call Delay3
;	call LoadGBPal
;	call LoadCurrentMapView
;	call Delay3
;	xor a
;	ldh [hWY], a

	ld hl, DiveMessageGoUnderText2
	call PrintText
;	ld hl, EmptyTextForDive
;	call PrintText

; how many underwater steps we can take
	CheckEvent EVENT_DIVE_GOT_OXYGEN_TANK
	ld hl, 300
	jr nz, .gotDiveSteps
	ld hl, 150 ; 999 for debugging
.gotDiveSteps
	ld a, h
	ld [wDiveSteps], a
	ld a, l
	ld [wDiveSteps + 1], a
    ; used only for forced re-emerging when oxygen is depleted
    ld a, [wCurMap]
    ld [wDiveFromWhichMap], a
    ld a, [wXCoord]
    ld [wDiveFromWhichX], a
    ld a, [wYCoord]
    ld [wDiveFromWhichY], a

    SetEvent EVENT_DIVE_GO_UNDER
    callfar FindDiveDestinationMap_FromAboveToSub
    SetEvent EVENT_GONNA_DIVE

;	call InitMapSprites
;	xor a
;	ld [wFontLoaded], a
;	call UpdateSprites

	call GBPalWhiteOutWithDelay3

	jp StartMenu_Pokemon.goBackToMap

DiveReemerge:
	ld a, [wWhichPokemon]
	ld hl, wPartyMonNicks
	call GetPartyMonName
;	call GBPalWhiteOutWithDelay3
;	call ClearSprites
;	call RestoreScreenTilesAndReloadTilePatterns

    SetEvent EVENT_DIVE_GO_ABOVE
    callfar FindDiveDestinationMap_FromSubToAbove
    SetEvent EVENT_GONNA_DIVE

;	ld a, SCREEN_HEIGHT_PX
;	ldh [hWY], a
;	call Delay3
;	call LoadGBPal
;	call LoadCurrentMapView
;	call Delay3
;	xor a
;	ldh [hWY], a

	ld hl, DiveMessageGoAboveText2
	call PrintText
;	ld hl, EmptyTextForDive
;	call PrintText

;	call InitMapSprites
;	xor a
;	ld [wFontLoaded], a
;	call UpdateSprites

	call GBPalWhiteOutWithDelay3

	jp StartMenu_Pokemon.goBackToMap

DiveMessageGoUnderText2::
	text_far _DiveMessageGoUnderText2
	text_end

;EmptyTextForDive:
;	text_far _SeviiIslandsDockEmptykMessage
;	text_end

DiveMessageGoAboveText2:
	text_far _DiveMessageGoAboveText2
	text_end

YouCannotDiveHereText:
	text_far _YouCannotDiveHereText
	text_end

CheckIfInOutsideLookingMap::
	call CheckIfInOutsideMap ; includes PLATEAU, ISLAND, OVERWORLD, OVERWORLD_SEVII tilesets and excludes SEVII_SEVEN_ISLAND_GYM_2
	ret z
; non-standard "outside" maps
	ld a, [wCurMapTileset]
	cp SHIP_PORT
	ret z
; non-tileset-based checks
	CheckEvent EVENT_IN_SEVII
	ld a, [wCurMap]
	jr nz, .sevii
	cp CELADON_MART_ROOF
	ret z
	cp CELADON_MANSION_ROOF
	ret z
	cp FORLORN_VALLEY
	ret z
	cp SS_ANNE_BOW
	ret
.sevii
	cp SEVII_DESOLATED_ROCK
	ret z
	cp SEVII_TANOBY_GARDEN
	ret

; shows the town map and lets the player choose a destination to fly to
ChooseFlyDestination: ; moved from home
	ld hl, wd72e
	res 4, [hl]
	farjp LoadTownMap_Fly
