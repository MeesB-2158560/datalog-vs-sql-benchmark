{
  description = "A minimal dev environment with yq and logging aliases";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux"; 
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          yq-go
          neovim
          zellij
          htop
          wget
          apptainer
          gzip
        ];

        shellHook = ''
          source .env
          echo "run bench to start the benchmark"
          
          # Your custom logging alias
          alias bench='./benchmark.sh 2>&1 | tee benchmark.log'
        '';
      };
    };
}
