ResetStatusAndHalveMoneyOnBlackout::
; Reset player status on blackout.
; edited to remove bumping into Pikachu ("bumpachu")
;	xor a
;	ld [wd435], a
	xor a ; gamefreak copypasting functions (double xor a)
	ld [wBattleResult], a
	ld [wWalkBikeSurfState], a
	ld [wIsInBattle], a
	ld [wMapPalOffset], a
	ld [wNPCMovementScriptFunctionNum], a
	ldh [hJoyHeld], a
	ld [wNPCMovementScriptPointerTableNum], a
	ld [wFlags_0xcd60], a

	ldh [hMoney], a
	ldh [hMoney + 1], a
	ldh [hMoney + 2], a
	call HasEnoughMoney
	jr c, .lostmoney ; never happens

; new for RP
	CheckEvent EVENT_ROCKET_PATH
	jr z, .notRP
; 0-ify player's money
	xor a
	ld [wPlayerMoney], a
	ld [wPlayerMoney + 1], a
	ld [wPlayerMoney + 2], a
	jr .lostmoney
.notRP
; BTV

	; Halve the player's money.
	ld a, [wPlayerMoney]
	ldh [hMoney], a
	ld a, [wPlayerMoney + 1]
	ldh [hMoney + 1], a
	ld a, [wPlayerMoney + 2]
	ldh [hMoney + 2], a
	xor a
	ldh [hDivideBCDDivisor], a
	ldh [hDivideBCDDivisor + 1], a
	ld a, 2
	ldh [hDivideBCDDivisor + 2], a
	predef DivideBCDPredef3
	ldh a, [hDivideBCDQuotient]
	ld [wPlayerMoney], a
	ldh a, [hDivideBCDQuotient + 1]
	ld [wPlayerMoney + 1], a
	ldh a, [hDivideBCDQuotient + 2]
	ld [wPlayerMoney + 2], a

.lostmoney
	ld hl, wd732
	set 2, [hl] ; "the target warp is a fly warp (bit 3 set or blacked out) or a dungeon warp (bit 4 set)"
	res 3, [hl] ; NOT "used warp pad, escape rope, dig, teleport, or fly, so the target warp is a "fly warp""
	set 6, [hl] ; "map destination is [wLastBlackoutMap] (usually the last used pokemon center, but could be the player's house)"
	ld a, %11111111
	ld [wJoyIgnore], a
	predef_jump HealParty
