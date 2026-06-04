{
  description = "Ephemeral PostgreSQL Benchmarking App";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      bench-script = pkgs.writeShellScriptBin "run-pg-bench" ''
        set -e

        # 1. Setup ephemeral environment
        PG_TMP=$(mktemp -d)
        export PGHOST="$PG_TMP"
        export PGDATA="$PG_TMP/data"
        export PGPORT=5435

        # Create data dir explicitly and hand ownership to user 1000
        mkdir -p "$PGDATA"
        chown -R 1000:1000 "$PG_TMP"
        
        cleanup() {
          echo "Stopping PostgreSQL and cleaning up..."
          # Run stop as user 1000 since root won't easily map back to the active process cluster
          ${pkgs.util-linux}/bin/setpriv --reuid 1000 --regid 1000 --clear-groups \
            ${pkgs.postgresql}/bin/pg_ctl stop -D "$PGDATA" -m immediate > /dev/null 2>&1 || true
          rm -rf "$PG_TMP"
        }
        trap cleanup EXIT

        # 2. Initialize and start Postgres dropped to unprivileged user (1000)
        ${pkgs.util-linux}/bin/setpriv --reuid 1000 --regid 1000 --clear-groups \
          ${pkgs.postgresql}/bin/initdb \
            --locale=C \
            --encoding=UTF8 \
            --auth=trust \
            -U root "$PGDATA" > /dev/null

        echo "Starting Postgres on socket: $PGHOST"
        ${pkgs.util-linux}/bin/setpriv --reuid 1000 --regid 1000 --clear-groups \
          ${pkgs.postgresql}/bin/pg_ctl \
            -l "$PG_TMP/log" \
            -o "-k $PGHOST -p $PGPORT -h \"\"" \
            start > /dev/null

        # Wait for readiness using the socket path
        until ${pkgs.postgresql}/bin/pg_isready -q -h "$PGHOST" -p $PGPORT; do
          sleep 0.1
        done

        # 3. Execute provided SQL files
        for sql_file in "$@"; do
          if [ -f "$sql_file" ]; then
            echo "--- Benchmarking: $sql_file ---"
            time ${pkgs.postgresql}/bin/psql -h "$PGHOST" -p $PGPORT -U root -d postgres -f "$sql_file"
          else
            echo "Error: File $sql_file not found."
          fi
        done
      '';
   in {
      apps.${system}.default = {
        type = "app";
        program = "${bench-script}/bin/run-pg-bench";
      };
    };
}
