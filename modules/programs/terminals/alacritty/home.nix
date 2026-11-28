{
  lib,
  config,
  ...
}:
let
  cfg = config.programs.terminals.alacritty;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};
in
{
  config = lib.mkIf cfg.enable {
    programs.alacritty = {
      enable = true;

      settings.colors = {
        primary = {
          background = palette.background;
          foreground = palette.foreground;
        };

        cursor = {
          text = palette.background;
          cursor = palette.cursor;
        };

        selection = {
          text = palette.background;
          background = palette.color8;
        };

        normal = {
          black = palette.color0;
          red = palette.color1;
          green = palette.color2;
          yellow = palette.color3;
          blue = palette.color4;
          magenta = palette.color5;
          cyan = palette.color6;
          white = palette.color7;
        };

        bright = {
          black = palette.color8;
          red = palette.color9;
          green = palette.color10;
          yellow = palette.color11;
          blue = palette.color12;
          magenta = palette.color13;
          cyan = palette.color14;
          white = palette.color15;
        };
      };
    };
  };
}
