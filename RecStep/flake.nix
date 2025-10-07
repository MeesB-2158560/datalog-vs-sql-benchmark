{
  description = "Python development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-python.url = "github:cachix/nixpkgs-python";
  };

  outputs = { self, nixpkgs, nixpkgs-python }: 
    let
      system = "x86_64-linux";
      # system = "x86_64-rwin";

      pythonVersion = "3.10.1";


      pkgs = import nixpkgs { inherit system; };
      myPython = nixpkgs-python.packages.${system}.${pythonVersion};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          myPython
          pkgs.ninja
          pkgs.cmake
        ];
       shellHook = ''
          python --version
          exec fish -C ' . .venv/bin/activate.fish;
          function pip
            if test (count $argv) -ge 1; and test $argv[1] = "install"
              command pip install --no-binary ":all:" $argv[2..-1]
            else
              command pip $argv
            end
          end'
        '';
      };
    };
}
