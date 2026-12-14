; In-game Options submenu. Zero is the default for every setting.
LegacyPlusMenu:
	xor a
	ld [wOptionsCursorLocation], a
.redraw
	xor a
	ldh [hAutoBGTransferEnabled], a
	hlcoord 0, 0
	lb bc, SCREEN_HEIGHT - 2, SCREEN_WIDTH - 2
	call TextBoxBorder
	hlcoord 2, 1
	ld de, .labels
	call PlaceString
	ld b, 0
.row
	push bc
	ld a, b
	call .setting
	ld a, [hl]
	cp c
	jr c, .valid
	xor a
	ld [hl], a
.valid
	; Each table entry is a six-character string plus terminator.
	ld h, d
	ld l, e
	ld bc, 7
	call AddNTimes
	ld d, h
	ld e, l
	pop bc
	push bc
	ld a, b
	hlcoord 12, 3
	ld bc, SCREEN_WIDTH * 2
	call AddNTimes
	call PlaceString
	pop bc
	inc b
	ld a, b
	cp 5
	jr c, .row
	hlcoord 1, 3
	ld a, [wOptionsCursorLocation]
	ld bc, SCREEN_WIDTH * 2
	call AddNTimes
	ld [hl], "▶"
	hlcoord 10, 13
	ld de, wPlayerMoney
	ld c, $e3
	call PrintBCDNumber
	ld a, 1
	ldh [hAutoBGTransferEnabled], a
	call Delay3
.wait
	call DelayFrame
	call JoypadLowSensitivity
	ldh a, [hJoy5]
	and START | B_BUTTON
	ret nz
	ld hl, wOptionsCursorLocation
	ldh a, [hJoy5]
	cp D_UP
	jr z, .up
	cp D_DOWN
	jr z, .down
	cp A_BUTTON
	jr nz, .direction
	ld a, [hl]
	cp 4
	jr nz, .right
	ldh a, [hJoyPressed]
	and A_BUTTON
	jr z, .wait
	call .addMoney
	jp .redraw
.direction
	cp D_LEFT
	jr z, .left
	cp D_RIGHT
	jr nz, .wait
.right
	ld a, [hl]
	call .setting
	ld a, [hl]
	inc a
	cp c
	jr c, .save
	xor a
	jr .save
.left
	ld a, [hl]
	call .setting
	ld a, [hl]
	and a
	jr nz, .previous
	ld a, c
.previous
	dec a
.save
	ld [hl], a
	jp .redraw
.up
	ld a, [hl]
	and a
	jr nz, .previous
	ld a, 5
	jr .previous
.down
	ld a, [hl]
	inc a
	cp 5
	jr c, .save
	xor a
	jr .save

; A = row. Return setting address in HL, option count in C, strings in DE.
.setting
	ld hl, .rows
	ld bc, 3
	push af
	call AddNTimes
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop af
	ld hl, wPlusDVs
	ld b, 0
	push bc
	ld c, a
	add hl, bc
	pop bc
	ret

.addMoney
	ld a, [wPlusCash]
	ld hl, wPlayerMoney + 1
	and a
	ld a, $10
	jr z, .add
	dec hl
	ld a, [wPlusCash]
	dec a
	ld a, 1
	jr z, .add
	ld a, $10
.add
	add [hl]
	daa
	ld [hl], a
	ret nc
	ld a, [wPlusCash]
	and a
	jr nz, .cap
	dec hl
	ld a, [hl]
	add 1
	daa
	ld [hl], a
	ret nc
.cap
	ld hl, wPlayerMoney
	ld a, $99
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

.labels
	db "LEGACY PLUS"
	next "PERFECT DV"
	next "BATTLE EXP"
	next "STAT EXP"
	next "CATCH RATE"
	next "ADD MONEY"
	next "WALLET"
	next "A:APPLY   B:BACK@"
.rows
	db 2
	dw .dv
	db 5
	dw .exp
	db 3
	dw .exp
	db 4
	dw .catch
	db 3
	dw .cash
.dv
	db "   OFF@", "    ON@"
.exp
	db "    1×@", "    2×@", "    4×@", "    0×@", "  0.5×@"
.catch
	db "    1×@", "    2×@", "    4×@", "ALWAYS@"
.cash
	db "    1K@", "   10K@", "  100K@"
