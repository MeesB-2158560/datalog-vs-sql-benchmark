{
  description = "CedarDB Benchmarking - Persistent Container, Ephemeral Data";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      bench-script = pkgs.writeShellScriptBin "run-cedar-bench" ''
        set -e

        # 1. Configuration
        CONTAINER_NAME="cedardb-bench-persistent"
        IMAGE="docker.io/cedardb/cedardb:latest"
        PORT=5434
        PASSWORD="postgres"

        # This directory persists on your host but we wipe its contents
        # so CedarDB always starts with a blank slate.
        DATA_DIR="$HOME/.cache/cedardb-bench-data"
        mkdir -p "$DATA_DIR"

        # 2. Cleanup: Stop the container but DON'T remove it
        cleanup() {
            ${pkgs.podman}/bin/podman rm -f "$CONTAINER_NAME" >/dev/null 2>&1 || true
#          ${pkgs.podman}/bin/podman stop "$CONTAINER_NAME" >/dev/null 2>&1 || true
        }
        trap cleanup EXIT

#            --ulimit stack=67108864:67108864 \
        # 3. Wipe the data from the persistent mount point
        rm -rf "$DATA_DIR"/*
        # 4. Start or Create the container
        if ! ${pkgs.podman}/bin/podman ps -a --format "{{.Names}}" | grep -q "^$CONTAINER_NAME$"; then
          ${pkgs.podman}/bin/podman run --name "$CONTAINER_NAME" \
            -e BUFFERSIZE="14G" \
            -e WORKMEMSIZE="31G" \
            --ulimit memlock=-1:-1 \
            -e CEDAR_PASSWORD="$PASSWORD" \
            -v "$DATA_DIR:/var/lib/cedardb" \
            -p $PORT:5432 \
            -d "$IMAGE"
        else
          ${pkgs.podman}/bin/podman start "$CONTAINER_NAME"
        fi

        MAX_RETRIES=40
        COUNT=0
        until ${pkgs.postgresql}/bin/pg_isready -h localhost -p $PORT -U postgres > /dev/null 2>&1; do
          sleep 0.5
          COUNT=$((COUNT + 1))
          if [ $COUNT -ge $MAX_RETRIES ]; then
            echo "Error: CedarDB failed to start."
            ${pkgs.podman}/bin/podman logs "$CONTAINER_NAME"
            exit 1
          fi
        done

        # 6. Execute SQL files
        for sql_file in "$@"; do
          if [ -f "$sql_file" ]; then
            echo "--- Benchmarking: $sql_file ---"
            time PGPASSWORD="$PASSWORD" ${pkgs.postgresql}/bin/psql \
                -h localhost -p $PORT -U postgres \
                -f "$sql_file"
          else
            echo "Error: File $sql_file not found."
          fi
        done
      '';
    in {
      apps.${system}.default = {
        type = "app";
        program = "${bench-script}/bin/run-cedar-bench";
      };
    };
}
