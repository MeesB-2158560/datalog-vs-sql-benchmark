{
  description = "Postgres Apptainer Runner";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };

      # Simplest possible pull. 
      # If this fails, your nixpkgs version is likely expecting 'hash' instead of 'sha256'
      # or vice-versa. I have provided both patterns below.
      postgres-docker = pkgs.dockerTools.pullImage {
        imageName = "postgres";
        # Replace this with the actual hash from the error message
        hash = "sha256-FKQaJKnr2agSM1136os/XV6eM20Sg6rxZqJKMMJMBb8=";
        imageDigest = "sha256:20edbde7749f822887a1a022ad526fde0a47d6b2be9a8364433605cf65099416";        
        # Some older versions of pullImage require these to be explicit:
        finalImageName = "postgres";
        finalImageTag = "16-alpine";
      };

    in {
      packages.${system}.default = pkgs.writeShellScriptBin "pg-run" ''
        set -e
        
        IMAGE="${postgres-docker}"
        PGDATA_HOST="$PWD/pg_data"
        RUN_DIR="$PWD/pg_run"
        
        mkdir -p "$PGDATA_HOST" "$RUN_DIR"

        # Cleanup trap
        cleanup() {
          echo "Cleaning up..."
          # Attempt to stop pg inside the container
          ${pkgs.apptainer}/bin/apptainer exec \
            --bind "$PGDATA_HOST":/var/lib/postgresql/data \
            --bind "$RUN_DIR":/var/run/postgresql \
            docker-archive:"$IMAGE" pg_ctl -D /var/lib/postgresql/data stop || true
          rm -rf "$RUN_DIR"
        }
        trap cleanup EXIT

        # The script to run inside the container
        CONTAINER_SCRIPT=$(cat <<EOF
          export PGDATA=/var/lib/postgresql/data
          [ ! -d "\$PGDATA/base" ] && initdb -D "\$PGDATA"
          
          # Start with socket in the bind-mounted run dir
          pg_ctl -D "\$PGDATA" -o "-k /var/run/postgresql" start
          
          # Wait for socket to appear
          until pg_isready -h /var/run/postgresql; do sleep 1; done

          # Run provided sql files
          for file in "\$@"; do
            if [ -f "\$file" ]; then
              echo "--- Executing \$file ---"
              time psql -h /var/run/postgresql -d postgres -f "\$file"
            else
              echo "File not found: \$file"
            fi
          done
EOF
        )

        # Launch Apptainer using the docker-archive target
        ${pkgs.apptainer}/bin/apptainer exec \
          --bind "$PGDATA_HOST":/var/lib/postgresql/data \
          --bind "$RUN_DIR":/var/run/postgresql \
          --env PAGER=cat \
          docker-archive:"$IMAGE" bash -c "$CONTAINER_SCRIPT" -- "$@"
      '';
    };
}
