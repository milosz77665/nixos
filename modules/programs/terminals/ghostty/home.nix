{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.terminals.ghostty;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};
  paletteName = config.theme.palette.variant;
  stripHash = color: lib.removePrefix "#" color;
  paletteEntries = map (index: "${toString index}=${palette."color${toString index}"}") (
    lib.range 0 15
  );
in
{
  config = lib.mkIf cfg.enable {
    programs.ghostty = {
      enable = true;
      package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;
      settings = {
        theme = paletteName;

        window-inherit-working-directory = true;
        window-decoration = false;
        window-padding-x = 4;
        window-padding-y = 4;
      };

      themes.${paletteName} = {
        background = stripHash palette.background;
        foreground = stripHash palette.foreground;
        cursor-color = stripHash palette.cursor;
        selection-background = stripHash palette.color8;
        selection-foreground = stripHash palette.foreground;
        palette = paletteEntries;
      };
    };
  };
}
