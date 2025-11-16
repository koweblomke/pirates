; Example to create an MegaRom of 128kB that use an ASCII 16K Mapper
; for Sjasm assembler

	output build/megarom.ROM

include "include.asm"

	defpage 0,04000H,PageSize
	page 0

	db	41h,42h
	dw	Init,0,0,0,0,0,0

Init:
    ; set screen mode immediately, as interrupts are enabled on entry
    call SetScreen5

    ; routine for initialize the memory mapper
include "mapper.asm"

	; init ram:
	ld hl,Tile_MyHMMC_Val
	ld de,Tile_MyHMMC
	ld bc,11
	ldir

	ld hl,Tile_MyHMMM_Val
	ld de,Tile_MyHMMM
	ld bc,15
	ldir

    ld  a,(0F3E0h)    ; BIOS keeps VDP reg #1 shadow here
    ld  (VDP_R1),a

TitleScreen:

	; ld	a,1
	; ld	(Seg_P6000_SW),a	; Load bank1 to segment1

    call ClearScreen				;Clear screen

	; ld hl,TileSet		    ;Tiles
	; ld bc,TileSetEnd-TileSet
	; call CopyTilesToVdp		;Copy the tiles to the VDP
	; ld hl, TileSetC
	; ld de,0
	; xor	a
	; call depack_loop

	; ld hl,TileMap1
	; call TilePatternToScreen
	ld a,:TileSetC
    ld (Seg_P6000_SW),a
    ; ld a,:img_title+1
    ; ld (ROM_SelectPage3b),a
    ld a,0
    ld  hl,0
    call SetVramWrite
    ld hl,TileSetC	; address of compressed gfx
    ld de,0		; address to load to in VRAM
    xor a		; start decompressing new data
    call depack_loop

Finished:
	jr	Finished	; Jump to itself endlessly.

;**************************************************************************************************
; Standard Libraries
;**************************************************************************************************

include "lib.asm"
include "bitbuster.asm"

;**************************************************************************************************
; Standard Banks
;**************************************************************************************************

include "banks/bank1.asm"
; include "banks/bank2.asm"
; include "banks/bank3.asm"
; include "banks/bank4.asm"
; include "banks/bank5.asm"
; include "banks/bank6.asm"
; include "banks/bank7.asm"

	map 0C000H

Tile_MyHMMC:		#0		;Tile definition command Vars 	
Tile_MyHMMC_DX:	    #2 		;DX 36,37	;Destination X
Tile_MyHMMC_DY:	    #2 		;DY 38,39	;Destination Y
Tile_MyHMMC_NX:	    #2 		;NX 40,41 	;Width=8px
Tile_MyHMMC_NY:	    #2 		;NY 42,43	;Height=8px
Tile_MyHMMCByte:	#1		;Color 44 	;First byte to write goes here
Tile_MyHMMC_MVC:    #2     	;Move 45	;Unused + Command 46	;HMMM command - Don't mess with this

Tile_MyHMMM:		#0		;Tile Copy command Vars 	
Tile_MyHMMM_SX:	    #2 		;SY 32,33	;Source Xpos
Tile_MyHMMM_SY:	    #2 		;SY 34,35	;Tiles start 512 pixels down
Tile_MyHMMM_DX:	    #2 		;DX 36,37	;Destination X
Tile_MyHMMM_DY:	    #2 		;DY 38,39	;Destination Y
Tile_MyHMMM_NX:	    #2 		;NX 40,41 	;Width=8px
Tile_MyHMMM_NY:	    #3 		;NY 42,43	;Height=8px + ;Color 44 	;unused
Tile_MyHMMM_MV:	    #2     	;Move 45	;Unused + ;Command 46	;HMMM command - Don't mess with this
				    
VDP_R1: #1

decompressSpace:  ds  1024	;4KB decompression buffer

; Xpos: #1
