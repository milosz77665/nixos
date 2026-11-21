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

  lib = inputs.nixpkgs.lib;

  vars = import ./loadVars.nix {
    inherit hostName customVarsPath;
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
  };

  modules = [
    ../../modules/core/nixos
    # Also imported in the Home Manager user module below: core.host and
    # core.theme defaults must be visible in both trees (specialArgs do not
    # cross that boundary).
    ../../modules/core/host.nix
    ../../modules/core/theme.nix
    {
      core.host.kind = "nixos";
    }
    (localLib.importers.mkModulesImporter {
      target = "system";
      basePath = ../../modules/programs;
    })
    (localLib.importers.mkModulesImporter {
      target = "system";
      basePath = ../../modules/hardware;
    })
    (localLib.importers.mkModulesImporter {
      target = "system";
      basePath = ../../modules/theme;
    })
    (localLib.importers.mkModulesImporter {
      target = "system";
      basePath = ../../modules/desktop;
    })
    (localLib.importers.mkModulesImporter {
      target = "system";
      basePath = ../../modules/profiles;
    })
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
              homeDirectory = vars.homeDirectory;
              stateVersion = vars.homeStateVersion;
            };

            imports = [
              modulesPath
              ../../modules/core/essentials.nix
              ../../modules/core/c-toolchain.nix
              ../../modules/core/host.nix
              ../../modules/core/theme.nix
              {
                core.host.kind = "nixos";
              }
              (localLib.importers.mkModulesImporter {
                target = "home";
                basePath = ../../modules/programs;
              })
              (localLib.importers.mkModulesImporter {
                target = "home";
                basePath = ../../modules/hardware;
              })
              (localLib.importers.mkModulesImporter {
                target = "home";
                basePath = ../../modules/theme;
              })
              (localLib.importers.mkModulesImporter {
                target = "home";
                basePath = ../../modules/desktop;
              })
              (localLib.importers.mkModulesImporter {
                target = "home";
                basePath = ../../modules/profiles;
              })
            ];
          };
      };
    }
  ];
}
