{ inputs, localLib }:
{
  hostName,
  system ? "aarch64-linux",
  customVarsPath ? null,
  customModulesPath ? null,
  customNixOnDroidPath ? null,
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

  nixOnDroidPath =
    if customNixOnDroidPath != null then
      customNixOnDroidPath
    else
      ../../hosts/${hostName}/nix-on-droid.nix;

  pkgs = import inputs.nixpkgs {
    inherit system;
    config.allowUnfree = true;
  };
in

inputs.nix-on-droid.lib.nixOnDroidConfiguration {
  inherit pkgs;

  extraSpecialArgs = {
    inherit vars;
    inherit localLib;
    inherit hostName;
    inherit pkgsUnstable;
  };

  modules = [
    modulesPath
    nixOnDroidPath
    # Also imported inside home-manager.config below for the same reason as in
    # mkSystem: core.host and core.theme defaults must be visible in both trees.
    ../../modules/core/host.nix
    ../../modules/core/theme.nix
    {
      core.host.kind = "droid";
    }
    (localLib.importers.mkModulesImporter {
      target = "droid";
      basePath = ../../modules/programs;
    })
    (localLib.importers.mkModulesImporter {
      target = "droid";
      basePath = ../../modules/theme;
    })
    (localLib.importers.mkModulesImporter {
      target = "droid";
      basePath = ../../modules/desktop;
    })
    (localLib.importers.mkModulesImporter {
      target = "droid";
      basePath = ../../modules/profiles;
    })
    {
      home-manager = {
        extraSpecialArgs = {
          inherit vars;
          inherit localLib;
          inherit hostName;
          inherit pkgsUnstable;
        };
        config = {
          # droid is always Linux, so no stdenv.isLinux check as in the other builders.
          core.c-toolchain.enable = lib.mkDefault true;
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
              core.host.kind = "droid";
            }
            (localLib.importers.mkModulesImporter {
              target = "home";
              basePath = ../../modules/programs;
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
