{
  description = "Ephemeral DuckDB Benchmarking App";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      bench-script = pkgs.writeShellScriptBin "run-duck-bench" ''
        for sql_file in "$@"; do
          if [ -f "$sql_file" ]; then
            
            # Now we use the actual file path instead of :memory:
            # Using < redirection as you requested
            time ${pkgs.duckdb}/bin/duckdb mydb.duckdb < "$sql_file"
            
          else
            echo "Error: File $sql_file not found."
          fi
        done

        rm -rf mydb.duckdb

      '';
    in {
      apps.${system}.default = {
        type = "app";
        program = "${bench-script}/bin/run-duck-bench";
      };
    };
}
