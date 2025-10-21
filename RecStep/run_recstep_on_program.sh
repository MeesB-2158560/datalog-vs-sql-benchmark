#!/bin/bash

# --- Usage ---
# Script to run RecStep benchmarks with specified program, threads, and dataset files.
#
# Usage: ./run_recstep_benchmark.sh <program_file> <threads_num> <dataset_file_1> [<dataset_file_2> ...]
#
# Arguments:
#   <program_file>   : Path to the Datalog program file (e.g., path/to/my_program.datalog)
#   <threads_num>    : Number of threads to use for RecStep.
#   <dataset_file_N> : One or more paths to the dataset files (e.g., path/to/edge.csv, path/to/node.csv)

# --- Argument Parsing ---
if [ "$#" -lt 3 ]; then
    echo "Error: Insufficient arguments provided."
    echo "Usage: ./run_recstep_benchmark.sh <program_file> <threads_num> <dataset_file_1> [<dataset_file_2> ...]"
    exit 1
fi

program="$1"
threads="$2"
# Shift twice to remove program and threads, leaving only dataset files
shift 2
dataset_files=("$@") # All remaining arguments are dataset files

# --- Input Validation ---
if [ ! -f "$program" ]; then
    echo "Error: Datalog program file '$program' not found."
    exit 1
fi

if ! [[ "$threads" =~ ^[0-9]+$ ]]; then
    echo "Error: Invalid number of threads '$threads'. Must be an integer."
    exit 1
fi

# Check if dataset files exist
for file in "${dataset_files[@]}"; do
    if [ ! -f "$file" ]; then
        echo "Error: Dataset file '$file' not found."
        exit 1
    fi
done

# --- Docker Container Management ---
CONTAINER_NAME="RecstepBenchmarkContainer"

echo "Stopping and removing any existing container named '$CONTAINER_NAME'..."
docker stop "$CONTAINER_NAME" > /dev/null 2>&1
docker rm "$CONTAINER_NAME" > /dev/null 2>&1

echo "Starting Docker container '$CONTAINER_NAME'..."
# Run in detached mode (-d) and allocate a pseudo-TTY (-t) for proper execution environment
docker run -dit --name "$CONTAINER_NAME" recstep

# Wait until /app/RecStep/Input exists in the container
echo "Waiting for container to be ready and /app/RecStep/Input directory to exist..."
until docker exec "$CONTAINER_NAME" [ -d /app/RecStep/Input ]; do
    echo -n "." # Print a dot for progress
    sleep 0.5
done
echo " Container ready."

# Create temporary directory for program in container
echo "Creating /app/tmp in container..."
docker exec "$CONTAINER_NAME" mkdir -p /app/tmp

# Copy Datalog program to container
echo "Copying Datalog program '$program' to '$CONTAINER_NAME:/app/tmp/program.datalog'..."
docker cp "$program" "$CONTAINER_NAME:/app/tmp/program.datalog"

# --- Initial Warm-up Run (to avoid first-run glitches) ---
# Execute the benchmark once without input data being present, and discard any output.
# This works around a bug/glitch where RecStep might fail on the very first run.
echo "Performing initial warm-up run of RecStep (output discarded)..."
program_command="python3 interpreter.py --program /app/tmp/program.datalog"
docker exec "$CONTAINER_NAME" bash -c "cd /app/RecStep/ && time ${program_command} >/dev/null 2>&1"
if [ $? -ne 0 ]; then
    echo "Warning: Warm-up run failed. This might indicate an issue with the Datalog program or RecStep setup."
    # Decide whether to exit or continue. For now, we'll continue.
fi

# --- Copy Dataset Files to Container ---
for file in "${dataset_files[@]}"; do
    filename=$(basename "$file")
    docker cp "$file" "$CONTAINER_NAME:/app/RecStep/Input/$filename"
    echo "Copied dataset $file to $CONTAINER_NAME:/app/RecStep/Input/$filename"
done
docker exec "$CONTAINER_NAME" sleep 1 # Give the container a moment to process copied files

# --- Configure RecStep in Container ---
echo "Setting 'threads_num' to $threads in RecStep/Config.json..."
docker exec "$CONTAINER_NAME" sed -i "s/\"threads_num\": *[0-9]\+;/\"threads_num\": $threads;/" /app/RecStep/Config.json
if [ $? -ne 0 ]; then
    echo "Error: Failed to set threads_num in Config.json. Check sed command or Config.json format."
fi

echo "Setting 'write_to_csv' to true in RecStep/Config.json..."
docker exec "$CONTAINER_NAME" sed -i "s/\"write_to_csv\": false,/\"write_to_csv\": true,/g" /app/RecStep/Config.json
if [ $? -ne 0 ]; then
    echo "Error: Failed to set write_to_csv in Config.json. Check sed command or Config.json format."
fi

# --- Execute Benchmark ---
echo "Executing benchmark in container..."
# The program command remains the same, as the Datalog program is now in /app/tmp/program.datalog
# And the interpreter runs from /app/RecStep/
docker exec "$CONTAINER_NAME" bash -c "cd /app/RecStep/ && time ${program_command}"
if [ $? -ne 0 ]; then
    echo "Error: RecStep benchmark execution failed."
fi

# Copy output to host
docker exec "$CONTAINER_NAME" sh -c "cd /app/RecStep/ && tar cf - *.csv" | tar xf - -C ./


# --- Cleanup (Optional, uncomment if you want to remove container after run) ---
# echo "Stopping and removing Docker container '$CONTAINER_NAME'..."
# docker stop "$CONTAINER_NAME"
# docker rm "$CONTAINER_NAME"
