#!/bin/bash
# Ensure we stop if any command fails
set -e

RUNFILE=$1
shift
DATAFILES=("$@")

cd /app/RecStep
for file in "${DATAFILES[@]}"; do
        cp /opt/code/execution/recstep/"$file" ./Input/
done

ls ./Input

rm -rf /opt/code/execution/qsstor
mkdir -p /opt/code/execution/qsstor
echo "qsstor storage:"
ls /opt/code/execution/qsstor
sync

THREADS=40

sed -i "s/\"threads_num\": *[0-9]\+;/\"threads_num\": $THREADS;/" Config.json
sed -i "s/\"write_to_csv\": false,/\"write_to_csv\": true,/g" Config.json

echo "Starting Warmup (Standard RecStep procedure)..."
python3 interpreter.py --program "$PROGRAM_PATH" >/dev/null 2>&1 || true

echo "Starting execution of $RUNFILE..."
time python3 interpreter.py --program "/opt/code/execution/recstep/$RUNFILE"
