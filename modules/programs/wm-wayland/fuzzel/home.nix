{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.wm-wayland.fuzzel;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};
  hex = color: "${lib.removePrefix "#" color}ff";
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    assertions = [
      {
        assertion = config.core.display-server == "wayland";
        message = "programs.wm-wayland.fuzzel requires core.display-server = \"wayland\".";
      }
      {
        assertion = config.theme.fonts.enable;
        message = "programs.wm-wayland.fuzzel requires theme.fonts.enable.";
      }
      {
        assertion = config.theme.icons.enable;
        message = "programs.wm-wayland.fuzzel requires theme.icons.enable.";
      }
    ];

    programs.fuzzel = {
      enable = true;
      settings = {
        main = {
          font = "${config.theme.fonts.monospace.name}:size=13";
          terminal = "${pkgs.ghostty}/bin/ghostty -e";
          prompt = "❯  ";
          icon-theme = config.theme.icons.name;
          layer = "overlay";
          lines = 10;
          width = 40;
          horizontal-pad = 20;
          vertical-pad = 20;
          inner-pad = 10;
        };
        colors = {
          background = hex palette.background;
          text = hex palette.foreground;
          match = hex palette.cursor;
          selection = hex palette.color8;
          selection-text = hex palette.color15;
          selection-match = hex palette.cursor;
          border = hex palette.color4;
        };
        border = {
          width = 2;
          radius = 12;
        };
      };
    };
  };
}
