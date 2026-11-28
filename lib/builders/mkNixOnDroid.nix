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
    inherit hostName customVarsPath lib;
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
    ../../modules/core/dotfiles.nix
    ({ config, ... }: {
      core.host.kind = "droid";
      user.userName = vars.user.name;

      # nix-on-droid fixes user.home; report a mismatch instead of overriding it.
      assertions = [
        {
          assertion = vars.homeDirectory == toString config.user.home;
          message = ''
            vars.homeDirectory for host "${hostName}" must match the nix-on-droid home directory.
            vars.homeDirectory: ${vars.homeDirectory}
            nix-on-droid user.home: ${toString config.user.home}
          '';
        }
      ];
    })
  ]
  ++ localLib.importers.mkRootImports {
    modulesPath = ../../modules;
    target = "droid";
    roots = localLib.flake.moduleRoots.byTarget.droid;
  }
  ++ [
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
            # username and homeDirectory are inherited from the nix-on-droid
            # account (user.userName and user.home).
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
              core.host.kind = "droid";
            }
          ]
          ++ localLib.importers.mkRootImports {
            modulesPath = ../../modules;
            target = "home";
            roots = localLib.flake.moduleRoots.byTarget.home;
          };
        };
      };
    }
  ];
}
