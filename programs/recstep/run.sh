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

THREADS=24
sed -i "s/\"threads_num\": *[0-9]\+,/\"threads_num\": $THREADS,/" Config.json
sed -i "s/\"write_to_csv\": *\(true\|false\),/\"write_to_csv\": true,/" Config.json



MAX_RETRIES=6
ATTEMPT=1
SUCCESS=false

while [ $ATTEMPT -le $MAX_RETRIES ]; do
    echo "Attempt $ATTEMPT of $MAX_RETRIES..."

    rm -rf /opt/code/execution/qsstor
    mkdir -p /opt/code/execution/qsstor
    sync
    
    echo "Starting Warmup (Standard RecStep procedure)..."
    python3 interpreter.py --program "$PROGRAM_PATH" >/dev/null 2>&1 || true

    set -o pipefail
    if time python3 interpreter.py --program "/opt/code/execution/recstep/$RUNFILE" 2>&1 | tee $LOG_FILE; then
        exit 0
    else
        # Check if the failure was the specific Relation race condition
        if grep -q "Unrecognized relation" "$LOG_FILE"; then
            echo "Random fail. Retrying in 5s..."
            sleep 5
            ((ATTEMPT++))
        else
            exit 1
        fi
    fi
done
