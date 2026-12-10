{
  description = "My personal NUR repository";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  inputs.flake-parts.url = "github:hercules-ci/flake-parts";
  inputs.neocities-deploy = {
    url = "github:kugland/neocities-deploy";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.flake-parts.follows = "flake-parts";
    inputs.devshell.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      flake-parts,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ ./modules ];

      systems = [
        "x86_64-linux"
        "i686-linux"
        "aarch64-linux"
        "armv6l-linux"
        "armv7l-linux"
      ];

      perSystem =
        {
          lib,
          pkgs,
          system,
          ...
        }:
        {
          packages =
            lib.filterAttrs (_: lib.isDerivation) (import ./. { inherit pkgs system; })
            # Re-exported from its own flake (flake output only, not on NUR).
            // lib.optionalAttrs (inputs.neocities-deploy.packages ? ${system}) {
              inherit (inputs.neocities-deploy.packages.${system}) neocities-deploy;
            };
        };
    };
}
