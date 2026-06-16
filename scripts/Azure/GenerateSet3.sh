#!/bin/bash
set -e # Exit on error

# 1. Define absolute paths to avoid confusion
BASE_DIR="/opt/code"
DATA_DIR="$BASE_DIR/data/set3"
TEMP_DIR="$BASE_DIR/scripts/Azure/temp_unzip"
rm -rf "$DATA_DIR"
mkdir -p "$DATA_DIR"
mkdir -p "$TEMP_DIR"
echo "Downloading data..."
wget -q -O my_data.zip "$URLSET3"

echo "Unzipping..."
unzip -q my_data.zip -d "$TEMP_DIR"
mv $TEMP_DIR/set3/* $DATA_DIR


# 3. Clean up
rm -rf "$TEMP_DIR" my_data.zip

# 4. Transform data ONLY in the destination folder
echo "Transforming all files recursively..."
find "$DATA_DIR" -type f | while read -r f; do
    echo "Processing $f"

    # 1. Create the CSV with header
    # We use a temporary file to avoid overwriting while reading
    awk 'BEGIN{print "x,y"} {print $1 "," $2}' "$f" > "$f.tmp"

    # 2. Move temp file back and ensure it has a .csv extension
    # This turns 'points-to.txt' into 'points-to.txt.csv' or just 'points-to.csv'
    base_path="${f%.*}" # Removes existing extension if you want cleaner names
    mv "$f.tmp" "${base_path}.csv"

    # 3. Remove the original if the name changed
    if [ "$f" != "${base_path}.csv" ]; then
        rm -f "$f"
    fi
done
echo "Done! Data is in $DATA_DIR"
