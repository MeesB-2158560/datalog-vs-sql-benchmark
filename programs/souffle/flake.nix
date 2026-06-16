{
  description = "Ephemeral Soufflé Benchmarking App with CSV Conversion";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      bench-script = pkgs.writeShellScriptBin "run-souffle-bench" ''
        set -e

        # 1. Convert all CSVs to Facts
        # We look for any .csv file in the current directory and run your script
        echo "--- Converting CSV files to .fact ---"
        for csv in *.csv; do
          if [ -f "$csv" ]; then
            echo "Converting $csv..."
            # Ensuring the script is executable and running it
            chmod +x ./convert.sh
            ./convert.sh "$csv"
          fi
        done

        # 2. Setup ephemeral output directory
        OUT_TMP=$(mktemp -d)
        
        cleanup() {
          echo "Cleaning up .fact files and $OUT_TMP..."
          # Clean up the generated .fact files to keep the directory pristine
          rm -f *.fact
	  echo "=> Count: <="
	  wc -l $OUT_TMP/*
          rm -rf "$OUT_TMP"
        }
        trap cleanup EXIT

        # 3. Execute all provided .dl files in a single Soufflé run
        # We pass all arguments ($@) directly to the souffle command
        if [ $# -gt 0 ]; then
          echo "--- Benchmarking Soufflé: $@ ---"
          
          # -F. : Look for .fact files in the current directory
          # -D  : Dump output relations into the temp folder
          time ${pkgs.souffle}/bin/souffle -F. -D"$OUT_TMP" "$@"
          
          echo "--- Benchmarking Complete ---"
        else
          echo "Error: No .dl files provided."
          exit 1
        fi
      '';
    in {
      apps.${system}.default = {
        type = "app";
        program = "${bench-script}/bin/run-souffle-bench";
      };

      devShells.${system}.default = pkgs.mkShell {
        buildInputs = [ pkgs.souffle ];
      };
    };
}
