SetDebugTeam:
	ld de, DebugTeam
.loop
	ld a, [de]
	cp -1
	ret z
	ld [wcf91], a
	inc de
	ld a, [de]
	ld [wCurEnemyLVL], a
	inc de
	call AddPartyMon
	jr .loop

DebugTeam:
	db CHARIZARD, 50
	db MGENGAR, 100
	db STARTER_PIKACHU, 100
;	db PIKACHU, 5
;	db KABUTO, 100
;	db MEW, 100
	db -1 ; end

DebugStart:
IF DEF(_DEBUG)
	xor a ; PLAYER_PARTY_DATA
	ld [wMonDataLocation], a

	; Fly anywhere.
	ld a, %11111111
	ld [wTownVisitedFlag], a
	ld a, %01111111 ; this to NOT enable Forlorn Valley
;	ld a, %00011111 ; this to NOT enable Forlorn Valley nor R4 nor R10 Pokecenters
;	ld a, %00000111
	ld [wTownVisitedFlag + 1], a

	ld a, %11111111
;	ld a, %00000111
	ld [wTownVisitedFlag_Sevii], a ; new, for sevii
	ld [wTownVisitedFlag_Sevii + 1], a ; new, for sevii

	; parkour record default (normally seeded by the One Island pier cutscene)
	ld a, 241
	ld [wParkourPathSeconds_Record], a

	; Get all badges except Earth Badge.
	ld a, ~(1 << BIT_EARTHBADGE)
;	ld a, %11111110
	ld a, %11111111
;	ld a, %00000010
;	ld a, %00000000
;	ld a, %11111100
;	ld a, %01111111
;	ld a, %01111011
	ld [wObtainedBadges], a

	call SetDebugTeam

	; Mewtwo/Arceus gets test moves
	ld a, ANCESTOR_PWR
	ld hl, wPartyMon1Moves
	ld [hl], a
	ld a, ANCESTOR_PWR
	ld hl, wPartyMon1Moves + 1
	ld [hl], a
	ld a, DIVE
	ld hl, wPartyMon1Moves + 2
	ld [hl], a
	ld a, ROCK_CLIMB
	ld hl, wPartyMon1Moves + 3
	ld [hl], a

	; Mew gets four HM moves.
	ld hl, wPartyMon2Moves
	ld a, WHIRLPOOL
	ld [hli], a
	ld a, WATERFALL
	ld [hli], a
	ld a, ROCK_SMASH
	ld [hli], a
	ld a, STRENGTH
	ld [hl], a

	; Pikachu gets Surf and Fly and Flash
	ld a, FLY
	ld hl, wPartyMon3Moves
	ld [hl], a
	ld a, CUT
	ld hl, wPartyMon3Moves + 1
	ld [hl], a
	ld a, SURF
	ld hl, wPartyMon3Moves + 2
	ld [hl], a
	ld a, FLASH
	ld hl, wPartyMon3Moves + 3
	ld [hl], a

; moves to other members
	ld a, AERIAL_ACE
	ld hl, wPartyMon4Moves
	ld [hli], a
	ld a, GRASSY_TERRAIN
	ld [hli], a
	ld a, STOMP
	ld [hli], a
	ld a, SOLARBEAM
	ld [hl], a
;
;	ld a, PERISH_SONG
;	ld hl, wPartyMon5Moves
;	ld [hli], a
;	ld a, CURSE
;	ld [hli], a
;	ld a, TOXIC_SPIKES
;	ld [hli], a
;	ld a, CONFUSE_RAY
;	ld [hl], a
;
;	ld a, WHIRLWIND
;	ld hl, wPartyMon6Moves
;	ld [hli], a
;	ld a, ROOST
;	ld [hli], a
;	ld a, CONFUSE_RAY
;	ld [hli], a
;	ld a, METRONOME
;	ld [hl], a

	; Pikachu get transformed into Starter Pikachu
	ld de, wPartyMon3OT
	ld hl, SamuelNameForPikachu3
	ld bc, NAME_LENGTH
	call CopyData ; copies bc bytes from hl to de
	ld de, wPartyMon3OTID
	xor a
	ld [de], a
	inc de
	ld [de], a

;; this adds a status (SLP, PSN, etc) to the n-th mon
;	ld hl, wPartyMon3Status
;	set PSN, [hl]
;	ld hl, wPartyMon4Status
;	set PSN, [hl]

    ; define who is shiny and/or delta
    ld a, 1
    ld hl, wPartyMon1CatchRate
    ld [hl], a
;	ld hl, wPartyMon2CatchRate
;	ld [hl], a
;	ld hl, wPartyMon3CatchRate
;	ld [hl], a
;	ld a, 2
;	ld hl, wPartyMon4CatchRate
;	ld [hl], a
;	ld hl, wPartyMon5CatchRate
;	ld [hl], a
;	ld hl, wPartyMon6CatchRate
;	ld [hl], a

	; Get some debug items.
	ld hl, wNumBagItems
	ld de, DebugItemsList
.items_loop
	ld a, [de]
	cp -1
	jr z, .items_end
	ld [wcf91], a
	inc de
	ld a, [de]
	inc de
	ld [wItemQuantity], a
	call AddItemToInventory
	jr .items_loop
.items_end

	; Complete the Pokédex.
	ld hl, wPokedexOwned
	call DebugSetPokedexEntries
	ld hl, wPokedexSeen
	call DebugSetPokedexEntries
	SetEvent EVENT_GOT_POKEDEX

    ; Set some attacks as seen
    ld hl, wAttackdexSeen
    ld a, %11001101
    ld a, %11111111
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hli], a
    ld [hl], a

	; Rival chose Jolteon. ; edited, unused
;	ld hl, wRivalStarter
;	ld a, RIVAL_STARTER_JOLTEON
;	ld [hli], a
	ld hl, wUnknownDebugByte
	ld a, NUM_POKEMON
	ld [hli], a ; hl = wUnknownDebugByte
	ld a, STARTER_PIKACHU
	ld [hl], a ; hl = wPlayerStarter

	; Select gender: 0 male, 1 female, 2 enby
	ld a, 0
	ld [wPlayerGender], a

	; Give max money.
	ld hl, wPlayerMoney
	ld a, $99
	ld [hli], a
	ld [hli], a
	ld [hl], a

    ; set Pikachu happiness and mood to max
    ld a, $FF
    ld [wPikachuHappiness], a
    ld [wPikachuMood], a

;	ld a, $1
;	ld [wChampionsRoomCurScript], a

;	ld a, $FE
;	ld [wPlayTimeHours], a
;	ld a, $FF
;	ld [wPlayTimeHours+1], a
	ld a, 59
	ld [wPlayTimeMinutes], a

	ld a, $D7
	ld [wNonShinyEncounters+1], a
	ld a, $05
	ld [wNonShinyEncounters], a

	ld a, %00110000
	ld [wDayNightCycle], a

;	ld a, HS_ROUTE_22_COIN_CASE_MEOWTH
;	ld [wMissableObjectIndex], a
;	predef ShowObject

;	SetEventRange EVENT_BEAT_VIRIDIAN_GYM_TRAINER_1, EVENT_BEAT_VIRIDIAN_GYM_TRAINER_8
;;	SetEvent EVENT_BEAT_OBSIDIAN_WAREHOUSE_FINAL_TRAINER_4
;	ld a, HS_VIRIDIAN_GYM_GUIDE_POST_LEAGUE
;	ld [wMissableObjectIndex], a
;	predef ShowObjectExtra
;	ld a, HS_VIRIDIAN_GYM_ITEM_2
;	ld [wMissableObjectIndex], a
;	predef ShowObjectExtra
;	ld a, HS_VIRIDIAN_GYM_GIOVANNI
;	ld [wMissableObjectIndex], a
;	predef HideObjectExtra

;	ld a, HS_ROUTE_21_OAK
;	ld [wMissableObjectIndex], a
;	predef ShowObject

;	ld a, HS_SEVII_FIVE_ISLAND_WAREHOUSE_1F_METALHEAD_1
;	ld [wMissableObjectIndex], a
;	predef ShowObjectSevii
;	ld a, HS_SEVII_FIVE_ISLAND_WAREHOUSE_1F_METALHEAD_2
;	ld [wMissableObjectIndex], a
;	predef ShowObjectSevii
;	ld a, HS_SEVII_FIVE_ISLAND_WAREHOUSE_1F_METALHEAD_3
;	ld [wMissableObjectIndex], a
;	predef ShowObjectSevii
;	ld a, HS_SEVII_FIVE_ISLAND_WAREHOUSE_1F_METALHEAD_4
;	ld [wMissableObjectIndex], a
;	predef ShowObjectSevii

;	callfar ShowExtraNPCsAfterObsidianGiovanni

	SetEvent EVENT_GOT_COIN_CASE
	ld a, 120
	ld [wPlayerCoins], a

;	SetEvent EVENT_ENHANCED_RODS

	SetEvent EVENT_PIKACHU_SASH_ENABLED

	SetEvent EVENT_CAUGHT_AT_LEAST_ONE_DELTA

	SetEvent EVENT_OBTAINED_SEEDS_BAG
;	SetEvent EVENT_FED_ALL_BIRBS

;	SetEvent EVENT_GOT_HM01
;	ResetEvent EVENT_SS_ANNE_LEFT

;	SetEvent EVENT_CAN_OPEN_PALLET_FIELDS

;	SetEvent EVENT_DIVE_GOT_OXYGEN_TANK

;	SetEvent EVENT_SEVII_DOTTED_HOLE_OPENED

	SetEvent EVENT_SEVII_UNLOCKED_TANOBY_CHAMBERS
;	SetEvent EVENT_SEVII_UNLOCKED_TANOBY_CHAMBER_MAJOR

;	SetEvent EVENT_ENABLED_IMPOSTER

	SetEvent EVENT_BEAT_OCHRE_GYM_ORAGE

;	SetEvent EVENT_EIGHT_ISLAND_CAVE_BEAT_BOTH_BLUE_AND_PINK

	SetEvent EVENT_SEVII_TICKET_UNLOCKED_UP_TO_8

;	SetEvent EVENT_BEAT_MANSION_RIVAL

;	SetEvent EVENT_SEVII_BEAT_AT_LEAST_ONE_SHRINE_SAGE
;	SetEvent EVENT_DEFEATED_SEVII_SAGE_ICHINO
;	SetEvent EVENT_DEFEATED_SEVII_SAGE_NIUE
;	SetEvent EVENT_DEFEATED_SEVII_SAGE_SANTRE
;	SetEvent EVENT_DEFEATED_SEVII_SAGE_YOTTRO
;	SetEvent EVENT_DEFEATED_SEVII_SAGE_GONQUE
;	SetEvent EVENT_DEFEATED_SEVII_SAGE_ROKUSEI
;	SetEvent EVENT_DEFEATED_SEVII_SAGE_NANETTE

;	SetEvent EVENT_SEVII_UNDERGROUND_BUTTON_PRESSED_ONE
;	SetEvent EVENT_SEVII_UNDERGROUND_BUTTON_PRESSED_TWO
;	SetEvent EVENT_SEVII_UNDERGROUND_BUTTON_PRESSED_THREE
;	SetEvent EVENT_SEVII_UNDERGROUND_BUTTON_PRESSED_FOUR
;	SetEvent EVENT_SEVII_UNDERGROUND_BUTTON_PRESSED_FIVE
;	SetEvent EVENT_SEVII_UNDERGROUND_BUTTON_PRESSED_SIX
;	SetEvent EVENT_SEVII_UNDERGROUND_BUTTON_PRESSED_SEVEN
;	callfar HideUndegroundGuard.hideGuards

	SetEvent EVENT_BEAT_LEAGUE_AT_LEAST_ONCE

;	SetEvent EVENT_BEAT_ALL_GYMS_REMATCH
;	SetEvent EVENT_BEAT_CHAMPION_FINAL_REMATCH

;	SetEvent EVENT_SEVII_BEAT_AT_LEAST_ONE_SHRINE_SAGE

;   SetEvent EVENT_BEAT_SAFARI_ZONE_NORTH_TRAINER_0
	SetEvent EVENT_BEAT_OBSIDIAN_WAREHOUSE_FINAL_TRAINER_4
;	SetEvent EVENT_BEAT_CHAMPION_FINAL_REMATCH
;	SetEvent EVENT_GOT_HM01
;	SetEvent EVENT_SS_ANNE_LEFT
;	SetEvent EVENT_LEFT_BILLS_HOUSE_AFTER_HELPING
;	SetEvent EVENT_RETURNED_LUNAR_RELIC
;	SetEvent EVENT_BEAT_POWER_PLANT_VOLTORB_0
;	SetEvent EVENT_BEAT_POWER_PLANT_VOLTORB_1
;	SetEvent EVENT_BEAT_POWER_PLANT_VOLTORB_2
;	SetEvent EVENT_BEAT_POWER_PLANT_VOLTORB_3
;	SetEvent EVENT_BEAT_POWER_PLANT_VOLTORB_4
;	SetEvent EVENT_BEAT_POWER_PLANT_VOLTORB_5
;	SetEvent EVENT_BEAT_POWER_PLANT_VOLTORB_6
;	SetEvent EVENT_BEAT_POWER_PLANT_VOLTORB_7

    SetEvent EVENT_OBTAIN_MAP_PIECE_1_BIRD_FAN_CLUB
    SetEvent EVENT_OBTAIN_MAP_PIECE_2_PIGEON
    SetEvent EVENT_OBTAIN_MAP_PIECE_3_TREASURE_HUNTER
    SetEvent EVENT_OBTAIN_MAP_PIECE_4_RESCUED_TRAVELER

	SetEvent EVENT_HAUNTED_HOUSE_4_MOM_IN_ROOM_SW

;	SetEvent EVENT_OBTAINED_SEEDS_BAG

;	SetEvent EVENT_DEFEATED_MISSINGNO
;	SetEvent EVENT_BEAT_INTERDIMENSIONAL_TRAVELER

;	SetEvent EVENT_UNLOCKED_DAYCARE_DV_IMPROVEMENT
;	SetEvent EVENT_UNLOCKED_DAYCARE_MORE_EXP
;	SetEvent EVENT_UNLOCKED_DAYCARE_STAT_EXP_HP
;	SetEvent EVENT_UNLOCKED_DAYCARE_STAT_EXP_ATK
;	SetEvent EVENT_UNLOCKED_DAYCARE_STAT_EXP_DEF
;	SetEvent EVENT_UNLOCKED_DAYCARE_STAT_EXP_SPD
;	SetEvent EVENT_UNLOCKED_DAYCARE_STAT_EXP_SPC

;	SetEvent EVENT_SS_ANNE_RETURNED

;	SetEvent EVENT_GOT_TM11
;	SetEvent EVENT_GOT_TM34
;	SetEvent EVENT_GOT_TM42
;	SetEvent EVENT_GOT_TM24
;	SetEvent EVENT_GOT_TM41
;	SetEvent EVENT_GOT_TM13
;	SetEvent EVENT_GOT_TM48
;	SetEvent EVENT_GOT_TM49
;	SetEvent EVENT_GOT_TM18
;	SetEvent EVENT_GOT_TM21
;	SetEvent EVENT_GOT_TM51
;	SetEvent EVENT_GOT_TM54
;	SetEvent EVENT_GOT_TM06
;	SetEvent EVENT_GOT_TM38
;	SetEvent EVENT_GOT_HM01
;	SetEvent EVENT_GOT_HM02
;	SetEvent EVENT_GOT_HM03
;	SetEvent EVENT_GOT_HM05
;	SetEvent EVENT_GOT_HM06
;	SetEvent EVENT_GOT_HM07

;	SetEvent EVENT_OPENED_PALLET_FIELDS

/*
;; BATTLE_FACILITY testing
	ld a, 1
	ld [wBattleFacilityStandardRecordNormalLC], a
	ld a, 0
	ld [wBattleFacilityHardcoreRecordNormalLC], a
	ld a, 3
	ld [wBattleFacilityStandardRecordInverseLC], a
	ld a, 4
	ld [wBattleFacilityHardcoreRecordInverseLC], a
;   ---
	ld a, 10
	ld [wBattleFacilityStandardRecordNormalNFE], a
	ld a, 20
	ld [wBattleFacilityHardcoreRecordNormalNFE], a
	ld a, 30
	ld [wBattleFacilityStandardRecordInverseNFE], a
	ld a, 40
	ld [wBattleFacilityHardcoreRecordInverseNFE], a
;   ---
	ld a, 254
	ld [wBattleFacilityStandardRecordNormalAG], a
	ld a, 42
	ld [wBattleFacilityHardcoreRecordNormalAG], a
	ld a, 5
	ld [wBattleFacilityStandardRecordInverseAG], a
	ld a, 255
	ld [wBattleFacilityHardcoreRecordInverseAG], a
;   ---
	ld a, 35
    ld [wBattleFacilityBacklogPPUPs], a
    ld a, 25
    ld [wBattleFacilityBacklogPerfecters], a
    ld a, 15
    ld [wBattleFacilityBacklogChromogenes], a
*/

	ld a, HS_SEVII_FOUR_ISLAND_HOUSE_PINK
	ld [wMissableObjectIndex], a
	predef ShowObjectSevii
	SetEvent EVENT_SEVII_CLEARED_CHRONO_WAREHOUSE

;	callfar SaffronCityHideRocketsShowCitizens

;	ROCKET PATH EVENTS

;	SetEvent EVENT_RP_RELYED_MESSAGE_CAPTAIN
;	SetEvent EVENT_GOT_HM01

;	SetEvent EVENT_RP_CONVINCED_MX_FUJI

;	SetEvent EVENT_SEVII_FACE_PINK_CELIOS_HOUSE

;	SetEvent EVENT_RP_UNLOCKED_SILPH

;	SetEvent EVENT_RP_KILLED_GIOVANNI

	ret

DebugSetPokedexEntries:
; only the first 3 mons
;	ld a, %00000111
;	ld [hl], a
;	ret
; normal
	ld b, wPokedexOwnedEnd - wPokedexOwned - 1
	ld a, %11111111
;	ld a, %10101010
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	ld [hl], %00000111
;	ld [hl], %00000001
	ret

SamuelNameForPikachu3: db "SAMUEL @" ; new, with a space to make it harder for players to emulate it

DebugItemsList:
	db CHEAT_CANDY, 1
	db TOWN_MAP, 1
	db TM_CASE, 1
	db MASTER_BALL, 11
	db STEAL_BALL, 99
	db MEGA_STONE_Y, 99
	db SLEEP_BAG, 1
	db PERFECTER, 99
	db GOLD_TEETH, 1
	db FULL_RESTORE, 99
	db MATCHA_TEA, 3
	db LIMIT_BREAKER, 10
	db SMASH_BALL, 15
	db ESCAPE_ROPE, 99
	db POKE_FLUTE, 1
	db SUPER_ROD, 1
	db ITEMFINDER, 1
	db LEGEND_CANDY, 42
	db RARE_CANDY, 42
	db MYSTERY_MAP, 1
	db CHROMOGENE, 99
;	db SEVII_COOKIE, 3
	db FLAME_PLUME, 1
	db SECRET_KEY, 1
	db CARD_KEY, 1
	db REVIVE, 99
;	db LIFT_KEY, 1
;	db GOLD_TEETH, 1
;	db ICE_ORB, 1
;	db THUNDER_ORB, 1
;	db FIRE_ORB, 1
	db MAX_REPEL, 3
	db LUNAR_RELIC, 1
;	db EXP_ALL, 1
    db SHINY_CHARM, 1
	db SILPH_SCOPE, 1
	db BICYCLE, 1
	db S_S_TICKET, 1
	db SEVII_TICKET, 1
	db -1 ; end

ELSE
	ret
ENDC
