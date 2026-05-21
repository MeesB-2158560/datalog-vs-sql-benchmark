#!/bin/bash
set -e

RUNFILE=$1
shift
DATAFILES=("$@")

cd /app/RecStep

# --- FIX 1: Fresh Slate for Quickstep Catalog ---
# Quickstep stores its catalog/tables persistently. If a previous benchmark
# crashed, this directory is corrupted. We MUST clean it before moving files.
echo "Cleaning up stale database states from previous runs..."
rm -rf /opt/code/execution/qsstor/*
rm -rf ./qsstor/*
rm -f ./catalog.json ./quickstep_catalog.xml # Clean up any catalog metadata if present

# Ensure input directory exists and clean old files out of it
mkdir -p ./Input
rm -f ./Input/*

# Now safely move the new files in
for file in "${DATAFILES[@]}"; do
    mv "/opt/code/execution/recstep/$file" "./Input/$file"
done

ls ./Input
THREADS=24
sed -i "s/\"threads_num\": *[0-9]\+,/\"threads_num\": $THREADS,/" Config.json
sed -i "s/\"write_to_csv\": *\(true\|false\),/\"write_to_csv\": true,/" Config.json

LOG_FILE=$(mktemp /tmp/recstep_log.XXXXXX)
trap 'rm -f "$LOG_FILE"' EXIT

MAX_RETRIES=6
ATTEMPT=1

while [ $ATTEMPT -le $MAX_RETRIES ]; do
    echo "Attempt $ATTEMPT of $MAX_RETRIES..."
    
    mkdir -p /opt/code/execution/qsstor
    chmod 777 /opt/code/execution/qsstor
    sync
    
    # --- FIX 2: Handle Python's fake exit code (sys.exit(0) on error) ---
    # We pipe python to tee, but we must check BOTH the log file content 
    # AND the actual success messages to know if it truly worked.
    time python3 interpreter.py --program "/opt/code/execution/recstep/$RUNFILE" 2>&1 | tee "$LOG_FILE"
    
    # Check if the execution was a genuine success 
    # (Checking for 'Exception' or 'failed' or 'RPC failed' in the log)
    if grep -qE "Exception:|failed|RPC failed|Unrecognized relation" "$LOG_FILE"; then
        echo "Execution failure detected in logs."
        
        if grep -qE "Unrecognized relation|RPC failed" "$LOG_FILE"; then
            echo "Quickstep/RPC crash detected. Nuking catalog and retrying in 5s..."
            rm -rf /opt/code/execution/qsstor/*
            sleep 5
            ((ATTEMPT++))
        else
            echo "Benchmark failed with an unrecoverable error. Exiting."
            exit 1
        fi
    else
        echo "Success!"
        exit 0
    fi
done

echo "Failed after $MAX_RETRIES attempts."
exit 1
