LF:	                equ	0Ah
CR:	                equ	0Dh

PageSize:		    equ	02000h	; 8kB
Seg_P6000_SW:	    equ	07000h	; Segment switch for page 6000h~7FFFh (KonamiSCC Mapper)
Seg_P8000_SW:	    equ	09000h	; Segment switch for page 8000h~BFFFh (KonamiSCC Mapper)
Seg_PA000_SW:	    equ	0B000h	; Segment switch for page A000h~BFFFh (KonamiSCC Mapper)

ENASLT:	            equ	0024h
INIT32:	            equ	006Fh
CHPUT:	            equ	00A2h	; Address of character output routine of main Rom BIOS
RSLREG:	            equ	0138h


LINL32:	            equ	0F3AFh
EXPTBL:	            equ	0FCC1h		; Extended slot flags table (4 bytes)
RG1SAV:	            equ 0F3E0h
BAKCLR:	            equ 0F3EAh
CALSLT:	            equ 0001Ch

; VDP - Write ports
VdpOut_Data:        equ $98
VdpOut_Control:     equ $99
VdpOut_Palette:     equ $9A
VdpOut_Indirect:    equ $9B

Vdp_SendByteData:   equ $9B

; VDP - Read Ports
VdpIn_Data:         equ $98
VdpIn_Status:       equ $99

; VRAM DEFAULT TABLES
VRAM_PATTERN:       equ $0000
VRAM_NAME:          equ $1800
VRAM_SPRATTR:       equ $1B00
VRAM_COLOR:         equ $2000
VRAM_SPRGEN:        equ $3800

; VDP COMMANDS 	
CLS_MyHMMV:	
CLS_MyHMMV_DX:	    defw $0000 	;DX 36,37
CLS_MyHMMV_DY:	    defw $0000 	;DY 38,39
CLS_MyHMMV_NX:	    defw $0100 	;NX 40,41
CLS_MyHMMV_NY:	    defw $00D4 	;NY 42,43		;$D4=212 (for V9K) use $C0 for 192
CLS_MyHMMV_Byte:    defb $00   	;Color 44		;Black
                    defb 0     			;Move 45		
		            defb %11000000 		;Command 46		;HMMV - Don't mess with this.

Tile_MyHMMC_Val:						;Tile definition command Vars 	
Tile_MyHMMC_DX_Val:		defw $0000 		;DX 36,37		;Destination Xpos
Tile_MyHMMC_DY_Val:		defw $0100 		;DY 38,39		;Tiles start 256 pixels down
Tile_MyHMMC_NX_Val:		defw $0008 		;NX 40,41		;Width=8px
Tile_MyHMMC_NY_Val:		defw $0008 		;NY 42,43		;Height=8px
Tile_MyHMMCByte_Val:	defb 255   		;Color 44		;First byte to write goes here
						defb 0     		;Move 45		;Not used
						defb %11110000 	;Command 46	 	;HMMC command - Don't mess with this!


Tile_MyHMMM_Val:						;Tile Copy command Vars 	
Tile_MyHMMM_SX_Val:	    defw $0000 		;SY 32,33	;Source Xpos
Tile_MyHMMM_SY_Val:	    defw $0100 		;SY 34,35	;Tiles start 512 pixels down
Tile_MyHMMM_DX_Val:	    defw $0000 		;DX 36,37	;Destination X
Tile_MyHMMM_DY_Val:	    defw $0000 		;DY 38,39	;Destination Y
Tile_MyHMMM_NX_Val:	    defw $0008 		;NX 40,41 	;Width=8px
Tile_MyHMMM_NY_Val:	    defw $0008 		;NY 42,43	;Height=8px
				  		defb 0     		;Color 44 	;unused
Tile_MyHMMM_MV_Val:	    defb 0     		;Move 45	;Unused
				    	defb %11010000 	;Command 46	;HMMM command - Don't mess with this 
