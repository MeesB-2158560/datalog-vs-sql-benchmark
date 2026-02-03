#!/usr/bin/env bash

# Check if a filename was provided
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 input.csv"
    exit 1
fi

INPUT_FILE="$1"
# Extract the base name (filename without extension)
BASE_NAME="${INPUT_FILE%.*}"
OUTPUT_FILE="${BASE_NAME}.facts"

# Perform the conversion: 
# 1. Remove the first line (header)
# 2. Replace commas with tabs
sed '1d; s/,/\t/g' "$INPUT_FILE" > "$OUTPUT_FILE"

echo "Conversion complete: $INPUT_FILE -> $OUTPUT_FILE"
