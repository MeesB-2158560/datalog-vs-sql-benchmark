{
  description = "CedarDB - Standalone Binary for HPC";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      cedardb-pkg = pkgs.stdenv.mkDerivation {
        pname = "cedardb";
        version = "latest";
        src = pkgs.fetchurl {
          url = "https://download.cedardb.com/latest/cedar-current-amd64.tar.xz";
          sha256 = "sha256-8se0SiJqYwuYIBdEzVSGlUeUNn6FmTCSBGk/t1W6IOE="; 
        };
        nativeBuildInputs = [ pkgs.autoPatchelfHook pkgs.gnutar pkgs.xz ];
        buildInputs = [ pkgs.stdenv.cc.cc.lib pkgs.libuuid pkgs.libxcrypt-legacy ];

        installPhase = ''
          mkdir -p $out/bin
          find . -name "cedardb" -type f -exec cp {} $out/bin/cedardb \;
          chmod +x $out/bin/cedardb
        '';
      };

run-script = pkgs.writeShellScriptBin "cedardb-bench" ''
  set -e

  # 1. Setup temporary workspace
  # We use /tmp to ensure fast I/O and avoid cluster quota issues
  DB_DIR=$(mktemp -d -p /tmp cedardb_db_XXXX)
  SOCKET_DIR="/tmp"
  
  # 2. Define a robust cleanup function
  cleanup() {
      echo "--- Shutting down CedarDB ---"
      if [ -n "$CEDAR_PID" ]; then
          kill "$CEDAR_PID" 2>/dev/null || true
          
          # Wait up to 10 seconds for a graceful exit
          # This prevents the "Directory not empty" error
          for i in {1..10}; do
              if ! kill -0 "$CEDAR_PID" 2>/dev/null; then
                  echo "CedarDB exited safely."
                  break
              fi
              sleep 1
          done
      fi
      
      # Final forceful cleanup if necessary
      rm -rf "$DB_DIR"
      echo "--- Cleanup complete ---"
  }

  # Ensure the cleanup runs on any exit (success, error, or manual cancel)
  trap cleanup EXIT

  # 3. Start CedarDB in Server Mode
  echo "--- Starting CedarDB ---"
  # We use --createdb to initialize the folder on the first run
  ${cedardb-pkg}/bin/cedardb \
    --createdb "$DB_DIR" \
    "$DB_DIR" &
  
  CEDAR_PID=$!

  # 4. Wait for the server to be ready
  # We check the Unix Domain Socket in /tmp (Postgres default)
  echo "--- Waiting for socket availability ---"
  COUNT=0
  MAX_RETRIES=30
  until ${pkgs.postgresql}/bin/pg_isready -h "$SOCKET_DIR" -U postgres > /dev/null 2>&1; do
      sleep 1
      COUNT=$((COUNT + 1))
   if [ "$COUNT" -ge "$MAX_RETRIES" ]; then
          echo "Error: CedarDB failed to start on $SOCKET_DIR within 30 seconds."
          exit 1
      fi
  done

  # 5. Execute Benchmarks
  # Arguments passed to this script are treated as SQL files to run
  for sql_file in "$@"; do
      if [ -f "$sql_file" ]; then
          echo "==="
          echo "Executing: $sql_file"
          echo "==="
          # -h /tmp uses the socket, bypassing password requirements
          time ${pkgs.postgresql}/bin/psql -h "$SOCKET_DIR" -U postgres -f "$sql_file"
      else
          echo "Warning: SQL file not found: $sql_file"
      fi
  done

  # Exit will now trigger the 'cleanup' trap defined above
'';
in {
      apps.${system}.default = {
        type = "app";
        program = "${run-script}/bin/cedardb-bench";
      };
    };
}
