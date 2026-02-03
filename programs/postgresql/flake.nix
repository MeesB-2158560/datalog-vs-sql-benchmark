{
  description = "Ephemeral PostgreSQL Benchmarking App";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      # The benchmark runner script
      bench-script = pkgs.writeShellScriptBin "run-pg-bench" ''
        set -e
        # 1. Setup ephemeral environment
        PG_TMP=$(mktemp -d)
        export PGHOST="$PG_TMP"
        export PGDATA="$PG_TMP/data"
        export PGPORT=5433
        
        # Cleanup trap: Ensures DB stops and files are deleted even if script fails
        cleanup() {
          echo "Stopping PostgreSQL and cleaning up $PG_TMP..."
          ${pkgs.postgresql}/bin/pg_ctl stop -m immediate > /dev/null 2>&1 || true
          rm -rf "$PG_TMP"
        }
        trap cleanup EXIT

        # 2. Initialize and Start
        ${pkgs.postgresql}/bin/initdb --auth=trust -U postgres "$PGDATA" > /dev/null
        ${pkgs.postgresql}/bin/pg_ctl -l "$PG_TMP/log" -o "-k $PGHOST -p $PGPORT" start > /dev/null

        # Wait for readiness
        until ${pkgs.postgresql}/bin/pg_isready -q -h localhost -p $PGPORT; do sleep 0.1; done
        
        # 3. Execute provided SQL files in order
        for sql_file in "$@"; do
          if [ -f "$sql_file" ]; then
            echo "--- Benchmarking: $sql_file ---"
            time ${pkgs.postgresql}/bin/psql -h localhost -p $PGPORT -U postgres -d postgres -f "$sql_file"
          else
            echo "Error: File $sql_file not found."
          fi
        done
      '';
    in {
      # This allows you to run it via `nix run`
      apps.${system}.default = {
        type = "app";
        program = "${bench-script}/bin/run-pg-bench";
      };
    };
}
