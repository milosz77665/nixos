{ lib, ... }:
let
  package = name: {
    type = "derivation";
    inherit name;
    outPath = "/nix/store/${name}";
  };

  pkgs = {
    nerd-fonts = {
      jetbrains-mono = package "jetbrains-mono";
      fira-code = package "fira-code";
      hack = package "hack";
    };
    noto-fonts = package "noto-fonts";
    noto-fonts-color-emoji = package "noto-fonts-color-emoji";
    liberation_ttf = package "liberation-fonts";
  };

  evaluate =
    settings:
    (lib.evalModules {
      specialArgs = { inherit pkgs; };
      modules = [
        ../../../modules/theme/font/default.nix
        ../../../modules/theme/font/home.nix
        {
          options = {
            fonts.fontconfig = lib.mkOption {
              type = lib.types.attrsOf lib.types.anything;
              default = { };
            };
            home.packages = lib.mkOption {
              type = lib.types.listOf lib.types.package;
              default = [ ];
            };
          };
          config.theme.font = settings;
        }
      ];
    }).config;
in
{
  "test modules.font: sets the configured family as the default monospace font" = {
    expr =
      (evaluate {
        enable = true;
        monospace.name = "FiraCode Nerd Font";
      }).fonts.fontconfig;
    expected = {
      enable = true;
      defaultFonts.monospace = [ "FiraCode Nerd Font" ];
    };
  };

  "test modules.font: leaves fontconfig and packages untouched when disabled" = {
    expr =
      let
        config = evaluate { enable = false; };
      in
      {
        inherit (config) fonts home;
      };
    expected = {
      fonts.fontconfig = { };
      home.packages = [ ];
    };
  };
}
