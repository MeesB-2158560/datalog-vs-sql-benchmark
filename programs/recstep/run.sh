#!/bin/bash
# Ensure we stop if any command fails
set -e

RUNFILE=$1
shift 
DATAFILES=("$@")

cd /app/RecStep
rm -rf ./Input/*
rm -rf /opt/code/execution/qsstor
mkdir -p ./Input
mkdir -p /opt/code/execution/qsstor
for file in "${DATAFILES[@]}"; do
        cp /opt/code/execution/recstep/"$file" ./Input/
done

echo "Starting execution of $RUNFILE..."
time python3 interpreter.py --program "/opt/code/execution/recstep/$RUNFILE"


rm ./Input/*
