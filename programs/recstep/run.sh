#!/bin/bash

RUNFILE=$1
shift
DATAFILES=("$@")

cd /app/RecStep

mkdir -p ./Input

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
    mkdir /opt/code/execution/qsstor
    chmod 777 /opt/code/execution/qsstor
    sync
    
    time python3 interpreter.py --program "/opt/code/execution/recstep/$RUNFILE" 2>&1 | tee "$LOG_FILE"
    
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
