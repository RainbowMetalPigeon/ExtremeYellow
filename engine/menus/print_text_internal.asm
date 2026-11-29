; new: originally this function was in home/print_text.asm, moved here to save space
; edited: added check for playing sound even under instant text printing

; This function is used to wait a short period after printing a letter to the
; screen unless the player presses the A/B button or the delay is turned off
; through the [wd730] or [wLetterPrintingDelayFlags] flags.
PrintLetterDelay_::
; new: no delay at all while the current dialogue is being skipped with START
	CheckEvent EVENT_TEXT_SKIP_ACTIVE
	ret nz
; new block for instant text printing, from Chatot4444
	ld a, [wOptions]
	and %111
	cp 1
	jr nz, .notInstantPrinting
; new, from Jojo: fix no-sound-with-instant-text bug
	push hl
	ld hl, wChannelSoundIDs + CHAN5
	ld a, [hli]
	add [hl]
	inc hl
	add [hl]
	inc hl
	add [hl]
	pop hl
	jr z, .continue
	SetEvent EVENT_SOUND_PLAYING_DURING_TEXT
.continue
	ret
.notInstantPrinting
; vanilla code
	ld a, [wd730]
	bit 6, a
	ret nz
	ld a, [wLetterPrintingDelayFlags]
	bit 1, a
	ret z
	push hl
	push de
	push bc

	ld a, [wLetterPrintingDelayFlags]
	bit 0, a
	jr z, .waitOneFrame
	ld a, [wOptions]
	dec a ; new, added to speed up text printing
	dec a ; new, added to speed up text printing
	and $f
	ldh [hFrameCounter], a
	jr .checkButtons
.waitOneFrame
	ld a, 1
	ldh [hFrameCounter], a
.checkButtons
	call Joypad
	ldh a, [hJoyPressed] ; new: START skips the rest of the dialogue
	call TryArmTextSkip ; new
	jr nz, .done ; new
	ldh a, [hJoyHeld]
.checkAButton
	bit BIT_A_BUTTON, a
	jr z, .checkBButton
	jr .endWait
.checkBButton
	bit BIT_B_BUTTON, a
	jr z, .buttonsNotPressed
.endWait
	call DelayFrame
	jr .done
.buttonsNotPressed ; if neither A nor B is pressed
	ldh a, [hFrameCounter]
	and a
	jr nz, .checkButtons
.done
	pop bc
	pop de
	pop hl
	ret

; new: WaitForSoundToFinish for the sound_* text commands.
; A sound often starts right after the text it belongs to (e.g. "obtained X!" + jingle),
; leaving no time to press START before it; so keep polling the joypad while it plays,
; and if START skips the dialogue, cut the sound short and stop waiting.
TextWaitForSoundToFinish::
	ld a, [wLowHealthAlarm]
	and $80
	ret nz
.loop
; same channels as WaitForSoundToFinish (5, 6 and 8)
	ld a, [wChannelSoundIDs + CHAN5]
	ld hl, wChannelSoundIDs + CHAN6
	or [hl]
	ld hl, wChannelSoundIDs + CHAN8
	or [hl]
	ret z
	call DelayFrame
	call Joypad
	ldh a, [hJoyPressed]
	call TryArmTextSkip
	jr z, .loop
; cut the sound: clear the sfx channels like PlaySound does before a new sound
; (music takes its hardware channels back on its next note) ...
	xor a
	ld [wChannelSoundIDs + CHAN5], a
	ld [wChannelSoundIDs + CHAN6], a
	ld [wChannelSoundIDs + CHAN7], a
	ld [wChannelSoundIDs + CHAN8], a
	ldh [rNR10], a ; no frequency sweep left on hardware channel 1
; ... and restart hardware channel 3 (wave) output, as the audio engine does when an sfx ends
	ldh [rNR30], a
	ld a, $80
	ldh [rNR30], a
	ret
