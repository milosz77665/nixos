{
  lib,
  config,
  ...
}:
let
  cfg = config.theme.nix-on-droid-theme;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};
in
{
  config = lib.mkIf cfg.enable {
    terminal = {
      font = config.theme.fonts.monospace.file;

      colors = {
        inherit (palette) background foreground cursor;

        inherit (palette)
          color0
          color1
          color2
          color3
          color4
          color5
          color6
          color7
          color8
          color9
          color10
          color11
          color12
          color13
          color14
          color15
          ;
      };
    };
  };
}
