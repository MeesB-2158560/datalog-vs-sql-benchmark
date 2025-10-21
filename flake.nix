{
  description = "datalog vs sql benchmark flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs, nixpkgs-python }: 
    let
      system = "x86_64-linux";

      pkgs = import nixpkgs { inherit system; };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
            pkgs.docker
        ];
      
      shellHook = ''
          exec fish -C ' echo "project shell entered"'
        '';
      };
    };
}
