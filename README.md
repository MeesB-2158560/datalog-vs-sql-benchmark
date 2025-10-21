This repo contains all code nessecery to run and benchmark sql and datalog engins

# Run Instructions
## RecStep
To run enter ./RecStep
and execute ``` nix develop .# ```

[!Note]
> inside the flake.nix the line `exec fish -C ' . .venv/bin/activate.fish` should be changed to the correct activation script for your shell
> the standard would be `exec bash -c ' . .venv/bin/activate`
