#!/usr/bin/env python3
import json
import sys

def convert_tiles_to_asm(json_file, output_file):
    """Convert tiles array from JSON to Z80 assembly with db directives"""
    
    # Read the JSON file
    with open(json_file, 'r') as f:
        data = json.load(f)
    
    # Extract tiles array
    tiles = data['layers'][0]['cels'][0]['tilemap']['tiles']
    
    # Open output file
    with open(output_file, 'w') as f:
        f.write("; Tilemap data generated from sprite.json\n")
        f.write("tilemap_data:\n")
        
        # Process 26 rows of 32 bytes each
        for row in range(26):
            start_idx = row * 32
            end_idx = start_idx + 32
            row_data = tiles[start_idx:end_idx]
            
            # Convert to comma-separated string with zero padding
            byte_str = ','.join(str(byte).zfill(3) for byte in row_data)
            f.write(f"    db {byte_str}\n")

if __name__ == "__main__":
    
    convert_tiles_to_asm(sys.argv[1], "tilemap_data.asm")
    print("Conversion complete! Output written to tilemap_data.asm")