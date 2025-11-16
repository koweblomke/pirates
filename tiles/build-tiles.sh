#!/usr/bin/env bash

set -euo pipefail

ASEFILE=$1

echo "Get Tilemap"
#export json and tileset png from asefile
/Applications/Aseprite.app/Contents/MacOS/aseprite -b $ASEFILE -script export.lua
# get tilemap from json
python3 convert_tiles.py dist/sprite.json 
sjasm tilemap_data.asm tilemap.bin
rm tilemap_data.asm tilemap.lst

echo "Get Tileset"
# get tileset asm from tileset png
MSXimg dist/tileset1.png -out tileset.asm -asm sjasm -bpc 4 || true
# remove trailing commas from asm file
sed -i '' 's/, $//g' tileset.asm
sjasm tileset.asm tileset.bin
rm tileset.asm tileset.lst