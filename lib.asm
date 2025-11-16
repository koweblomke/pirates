; Setup Screen 5 - Interrupts are disabled
SetScreen5:
    ld hl,00101h
	ld (BAKCLR),hl
	ld ix,0005Fh
	ld iy,0
	ld A,5   ;Screen 5
	call CALSLT
	; set SpriteMode to 16x16 
	ld a,(RG1SAV)
	or 2
	ld b,a
	ld c,1
	ld ix,00047h
	ld iy,0
	call CALSLT
    ret

VDP_ready:
    ld a,2
    di
    out (VdpOut_Control),a     ; select s#2
    ld a,15 + 128
    out (VdpOut_Control),a
    in a,(VdpIn_Status)
    rra
    ld a,0          ; back to s#0, enable ints
    out (VdpOut_Control),a
    ld a,15 + 128
    ei
    out (VdpOut_Control),a     ; loop if vdp not ready (CE)
    jp c,VDP_ready
	ret

VDP_HMMV:	
	ld a,36				;AutoInc From 36
	out (VdpOut_Control),a		
	ld a,128+17			;R#17  [AII] [ 0 ] [R5 ] [R4 ] [R3 ] [R2 ] [R1 ] [R0 ] 		Indirect Register 128=no inc
	out (VdpOut_Control),a

	ld c,VdpOut_Indirect
	call VDP_ready
[11] outi
	ret

VDP_HMMC:						;Fill ram from calculated values (first in A)
	;Set the autoinc for more data
	ld a,36				;AutoInc From 36
	out (VdpOut_Control),a		
	ld a,128+17			;R#17  [AII] [ 0 ] [R5 ] [R4 ] [R3 ] [R2 ] [R1 ] [R0 ] 		Indirect Register 128=no inc
	out (VdpOut_Control),a

	ld c,VdpOut_Indirect
	call VDP_ready
[11] outi
	ld a,128+44			;128 = NO Increment ;R#44    Color byte
	out (VdpOut_Control),a		
	ld a,128+17			;R#17  [AII] [ 0 ] [R5 ] [R4 ] [R3 ] [R2 ] [R1 ] [R0 ] 		Indirect Register
	out (VdpOut_Control),a
	ret

;
; Fast DoCopy, by Grauw
; In:  HL = pointer to 15-byte VDP command data
; Out: HL = updated
;
VDP_HMMM:
    ld a,32
    di
    out (VdpOut_Control),a
    ld a,17 + 128
    out (VdpOut_Control),a
    ld c,VdpOut_Indirect
	call VDP_ready
[15] outi            ; 15x OUTI
    ret

    ; Disable display (clear bit 6 of R#1)
disableVDP:
    ld  a,(VDP_R1)
    res 6,a
    ld  (VDP_R1),a
	di
    out (VdpOut_Control),a
  	ld  a,1+128
	out (VdpOut_Control),a
	ei
  	ret

enableVDP:
    ld  a,(VDP_R1)
    set 6,a
    ld  (VDP_R1),a
	di
    out (VdpOut_Control),a
    ld  a,1+128
    out (VdpOut_Control),a
	ei
	ret


ClearScreen:
	ld hl,CLS_MyHMMV
	call VDP_HMMV
	ret


CopyTilesToVdp:
    ld de, 0		        ;Tile 0 (Tiles start 512 lines down)
CopyNextTileToVdp:
	push de
	push bc
		ld a,(hl)
		push hl
			ld (Tile_MyHMMCByte),a
			ld a,e
			and %00011111				;Get the Xpos, 32 tiles per 256 pixel line, so keep 5 bits
			add a,a
			add a,a
			add a,a
			ld (Tile_MyHMMC_DX), a
			ld a,e
			and %11100000				;Get the Ypos, need to skip the first 5 bits,
			rr d						;Note we're only currently supporting MAX 256 tiles
			rr a
			rr d
			rr a
			ld (Tile_MyHMMC_DY),a
			ld hl,Tile_MyHMMC
			call VDP_HMMC
		pop hl
	pop bc
	pop de
	inc hl						;We wrote one byte already
	dec bc						;so alter HL and BC
CopyTilesToVdp_Again:		
	ld a,(hl)
	out (Vdp_SendByteData),a	;Copy all the other bytes to the area with OUTs
	inc hl
	dec bc
	ld a,b
	or c
	ret z               ;Done all tiles have been copied
	ld a,c
	and %00011111
	jr nz,CopyTilesToVdp_Again					
	inc de				;We've finished a tile, so start the next one
	jp CopyNextTileToVdp


TilePatternToScreen: ; HL points to pattern (must be 32 x 26 tiles ( 32x8=256 by 26x8=208 pixels))
	xor a
	ld (Tile_MyHMMM_DX),a
	ld (Tile_MyHMMM_DY),a
	
	ld b,32
	ld c,26
	call disableVDP
NextTileToScreen:
	ld a,(hl)
	ld d,a
	and %00011111
	add a,a
	add a,a
	add a,a
	ld (Tile_MyHMMM_SX),a
	ld a,d
	and %11100000
	srl a
	srl a
	ld (Tile_MyHMMM_SY),a
	
	push hl
	push bc
		ld hl,Tile_MyHMMM
		call VDP_HMMM
	pop bc
	pop hl

	ld a,(Tile_MyHMMM_DX)
	add 8
	ld (Tile_MyHMMM_DX),a
	inc hl
	djnz NextTileToScreen

	ld a,(Tile_MyHMMM_DY)
	add 8
	ld (Tile_MyHMMM_DY),a

	ld b,32
	dec c
	xor a
	or c
	jp nz,NextTileToScreen 
	call enableVDP
	ret


;--------------------------------------------------
; unpack gfx to vram
;--------------------------------------------------
depack_loop:
    push de		; push VRAM address

    ld de,decompressSpace	; decompress to this address
    call bitbuster.depack
    
    pop de		; pop VRAM address
    
    push af		; push blocks remaining status
    push hl		; push pointer to next compressed block
    push de		; push VRAM address
    push bc		; push length of decompressed data
    
    ld hl,decompressSpace	; address of decompressed data


    ; repeat b-times
    ld c,$98
    ld b,0
    otir
    ld b,0
    otir
    ld b,0
    otir
    ld b,0
    otir

    pop bc		; pop length of decompressed data
    pop hl		; pop VRAM address

    add hl,bc	; calculate VRAM address for next block
    ex de,hl	; and put it in DE
    pop hl		; pop pointer to next compressed block
    pop af		; pop blocks remaining status

    jr nz,depack_loop	; loop while more blocks remaining
    ret

; include "depack.asm"

SetVramWrite:
; routine : Set Vram Pointer in write mode.
; in      : A - page, HL - offset
; out     : none.
; cmnt    : none.
	di
	out	($99),a	 	; out page to 			register #14 of the VDP
	ld	a,14+128	;
	out	($99),a	;
	ld	a,l	; Get LSB of offset
	out	($99),a	; out to VDP
	ld	a,h	; Get MSB of offset
	and	$3f	; clear last two bits
	or	$40	; set bit 6 (write)
	out	($99),a	; iut to VDP
	ei
	ret
