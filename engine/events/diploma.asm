DisplayDiploma::
	call SaveScreenTilesToBuffer2
	call GBPalWhiteOutWithDelay3
	call ClearScreen
	xor a
	ld [wUpdateSpritesEnabled], a
	ld hl, wd730
	set 6, [hl]
	callfar _DisplayDiploma
	call WaitForButtonPress_NoSkip ; edited: a screen, not a dialogue close, so START-skip must not hide it
	ld hl, wd730
	res 6, [hl]
	call GBPalWhiteOutWithDelay3
	call ReloadTilesetTilePatterns
	call RestoreScreenTilesAndReloadTilePatterns
	call ReloadTilesetTilePatterns ; new, to expand tileset
	call Delay3
	jp GBPalNormal
