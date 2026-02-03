{
  description = "RecStep Benchmarking - Automatic Podman Build and Run";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      bench-script = pkgs.writeShellScriptBin "run-recstep" ''
        set -e

        # --- 1. Configuration ---
        CONTAINER_NAME="RecstepBenchmarkContainer"
        IMAGE_NAME="recstep-auto"
        THREADS=4
        # Get the directory where the flake is located to find the Dockerfile
        FLAKE_DIR=$(pwd) 

        if [ "$#" -lt 2 ]; then
          echo "Usage: nix run . -- <program.datalog> <data1.csv> [data2.csv ...]"
          exit 1
        fi

        PROGRAM_FILE=$(realpath "$1")
        shift
        DATASET_FILES=("$@")

        # --- 2. Automatic Build ---
        if [ -f "$FLAKE_DIR/Dockerfile" ]; then
          echo "Checking/Building RecStep image..."
          # Using --pull=never to keep it fast if image exists, 
          # but it will build if the Dockerfile or context changed.
          ${pkgs.podman}/bin/podman build -t "$IMAGE_NAME" "$FLAKE_DIR"
        else
          echo "Error: Dockerfile not found in $FLAKE_DIR"
          exit 1
        fi

        # --- 3. Cleanup & Start ---
        echo "Initializing container..."
        ${pkgs.podman}/bin/podman stop "$CONTAINER_NAME" >/dev/null 2>&1 || true
        ${pkgs.podman}/bin/podman rm "$CONTAINER_NAME" >/dev/null 2>&1 || true

        ${pkgs.podman}/bin/podman run \
          --memory-swap=-1 \
          --cpus="$THREADS" \
          -dit \
          --name "$CONTAINER_NAME" \
          "$IMAGE_NAME"

        # --- 4. Readiness Check ---
        echo "Waiting for environment readiness..."
        until ${pkgs.podman}/bin/podman exec "$CONTAINER_NAME" [ -d /app/RecStep/Input ]; do
          echo -n "."
          sleep 1
        done
        echo " Ready."

        # --- 5. Inject Files ---
        ${pkgs.podman}/bin/podman exec "$CONTAINER_NAME" mkdir -p /app/tmp
        ${pkgs.podman}/bin/podman cp "$PROGRAM_FILE" "$CONTAINER_NAME:/app/tmp/program.datalog"

        for file in "''${DATASET_FILES[@]}"; do
          ${pkgs.podman}/bin/podman cp "$(realpath "$file")" "$CONTAINER_NAME:/app/RecStep/Input/"
          echo "Uploaded: $(basename "$file")"
        done

        # --- 6. Configuration Fixes ---
        ${pkgs.podman}/bin/podman exec "$CONTAINER_NAME" sed -i "s/\"threads_num\": *[0-9]\+;/\"threads_num\": $THREADS;/" /app/RecStep/Config.json
        ${pkgs.podman}/bin/podman exec "$CONTAINER_NAME" sed -i "s/\"write_to_csv\": false,/\"write_to_csv\": true,/g" /app/RecStep/Config.json

        # --- 7. Execution ---
        echo "Starting Warmup (Standard RecStep procedure)..."
        ${pkgs.podman}/bin/podman exec "$CONTAINER_NAME" bash -c "cd /app/RecStep/ && python3 interpreter.py --program /app/tmp/program.datalog >/dev/null 2>&1 || true"
        
        echo "Running Main Benchmark..."
        time ${pkgs.podman}/bin/podman exec "$CONTAINER_NAME" bash -c "cd /app/RecStep/ && python3 interpreter.py --program /app/tmp/program.datalog"

        # --- 8. Export Results ---
        echo "Pulling results to host..."
        # This streams the tar directly from the container to the host filesystem
        ${pkgs.podman}/bin/podman exec "$CONTAINER_NAME" sh -c "cd /app/RecStep/ && tar cf - *.csv" | tar xf - 
        
        echo "Success. CSV files are in the current directory."
      '';
    in {
      apps.${system}.default = {
        type = "app";
        program = "${bench-script}/bin/run-recstep";
      };
    };
}
