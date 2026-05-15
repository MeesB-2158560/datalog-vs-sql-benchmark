#!/bin/bash
set -e # Exit on error

# 1. Define absolute paths to avoid confusion
BASE_DIR="/opt/code"
DATA_DIR="$BASE_DIR/data/set3"
TEMP_DIR="$BASE_DIR/scripts/Azure/temp_unzip"

mkdir -p "$DATA_DIR"
mkdir -p "$TEMP_DIR"

echo "Downloading data..."
wget -q -O my_data.zip "$URLSET3"

echo "Unzipping..."
unzip -q my_data.zip -d "$TEMP_DIR"

# 2. Move files carefully
# Assuming the zip contains files directly or in a subfolder
find "$TEMP_DIR" -type f -exec mv {} "$DATA_DIR/" \;

# 3. Clean up
rm -rf "$TEMP_DIR" my_data.zip

# 4. Transform data ONLY in the destination folder
cd "$DATA_DIR"
echo "Transforming CSVs in $(pwd)..."
for f in *; do
    [ -f "$f" ] || continue
    # This AWK is safe because we are not in the script directory
    awk 'BEGIN{print "x,y"} {print $1 "," $2}' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
done

echo "Done! Data is in $DATA_DIR"
