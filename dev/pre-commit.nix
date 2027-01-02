{ inputs, ... }:
{
  imports = [ inputs.git-hooks-nix.flakeModule ];

  perSystem =
    { config, ... }:
    {
      pre-commit.settings.hooks = {
        deadnix.enable = true;
        statix.enable = true;
      };

      # nix develop .#pre-commit
      devShells.pre-commit = config.pre-commit.devShell;
    };
}
