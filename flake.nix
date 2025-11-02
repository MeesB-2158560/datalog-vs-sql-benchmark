{
  description = "datalog vs sql benchmark flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs}: 
    let
      system = "x86_64-linux";

      pkgs = import nixpkgs { 
          inherit system; 
          config.allowUnfree = true;
          };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
            pkgs.docker
            pkgs.wget
            pkgs.ant
            pkgs.jetbrains.datagrip
            pkgs.zulu
        ];
      shellHook = ''
          exec fish -C ' echo "project shell entered"'
        '';
      };
    };
}
