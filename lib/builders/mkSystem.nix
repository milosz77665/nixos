{ inputs, localLib }:
{
  hostName,
  system ? "x86_64-linux",
  customVarsPath ? null,
  customModulesPath ? null,
  customConfigurationPath ? null,
}:
let
  pkgsUnstable = import inputs.nixpkgs-unstable {
    inherit system;
    config.allowUnfree = true;
  };
  pkgsQtile = import inputs.nixpkgs-qtile {
    inherit system;
    config.allowUnfree = true;
  };

  lib = inputs.nixpkgs.lib;

  vars = import ./loadVars.nix {
    inherit hostName customVarsPath lib;
    requiredPaths = localLib.utils.varsSchemaPaths.nixosRequiredPaths;
    requireSystemStateVersion = true;
  };

  modulesPath =
    if customModulesPath != null then customModulesPath else ../../hosts/${hostName}/modules.nix;

  configurationPath =
    if customConfigurationPath != null then
      customConfigurationPath
    else
      ../../hosts/${hostName}/configuration.nix;
in

inputs.nixpkgs.lib.nixosSystem {
  inherit system;

  specialArgs = {
    inherit vars;
    inherit localLib;
    inherit hostName;
    inherit pkgsUnstable;
    inherit pkgsQtile;
  };

  modules = [
    ../../modules/core/nixos
    # Also imported in the Home Manager user module below: core.host and
    # core.theme defaults must be visible in both trees (specialArgs do not
    # cross that boundary).
    ../../modules/core/host.nix
    ../../modules/core/theme.nix
    ../../modules/core/dotfiles.nix
    {
      core.host.kind = "nixos";
    }
  ]
  ++ localLib.importers.mkRootImports {
    modulesPath = ../../modules;
    target = "system";
    roots = localLib.flake.moduleRoots.byTarget.system;
  }
  ++ [
    modulesPath
    configurationPath
    inputs.home-manager.nixosModules.home-manager
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "bak";
        extraSpecialArgs = {
          inherit vars;
          inherit localLib;
          inherit hostName;
          inherit pkgsUnstable;
        };
        users.${vars.user.name} =
          { pkgs, ... }:
          {
            core.c-toolchain.enable = lib.mkDefault pkgs.stdenv.isLinux;
            programs.home-manager.enable = true;
            home = {
              username = vars.user.name;
              # homeDirectory is inherited from the NixOS account set in
              # modules/core/nixos/user.nix.
              stateVersion = vars.homeStateVersion;
            };

            imports = [
              modulesPath
              ../../modules/core/essentials.nix
              ../../modules/core/c-toolchain.nix
              ../../modules/core/host.nix
              ../../modules/core/theme.nix
              ../../modules/core/dotfiles.nix
              {
                core.host.kind = "nixos";
              }
            ]
            ++ localLib.importers.mkRootImports {
              modulesPath = ../../modules;
              target = "home";
              # The host module set is imported here too and may reference
              # `hardware.*`, so this tree needs the same roots as the system.
              roots = localLib.flake.moduleRoots.byTarget.system;
            };
          };
      };
    }
  ];
}
