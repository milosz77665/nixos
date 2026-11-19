{
  lib,
  config,
  ...
}:
let
  cfg = config.theme.palette;
  palette = cfg.palettes.${cfg.variant};

  colorNames = map (index: "color${toString index}") (lib.range 0 15);

  colorsJson = builtins.toJSON {
    special = {
      inherit (palette) background foreground cursor;
    };
    colors = lib.genAttrs colorNames (name: palette.${name});
  };

  rofiColors = ''
    * {
        background:                     ${palette.background};
        foreground:                     ${palette.foreground};
        normal-background:              ${palette.background};
        normal-foreground:              ${palette.foreground};
        alternate-normal-background:    ${palette.color8};
        alternate-normal-foreground:    ${palette.foreground};
        selected-normal-background:     ${palette.color4};
        selected-normal-foreground:     ${palette.background};
        active-background:              ${palette.color2};
        active-foreground:              ${palette.background};
        urgent-background:              ${palette.color1};
        urgent-foreground:              ${palette.background};
        selected-active-background:     ${palette.color6};
        selected-active-foreground:     ${palette.foreground};
        selected-urgent-background:     ${palette.color9};
        selected-urgent-foreground:     ${palette.foreground};
    }
  '';

  waybarColors = ''
    :root {
        --bg: ${palette.background};
        --fg: ${palette.foreground};
        --accent: ${palette.color4};
        --urgent: ${palette.color1};
        --ok: ${palette.color2};
        --dim: ${palette.color8};
        --cursor: ${palette.cursor};
    ${lib.concatMapStringsSep "\n" (name: "    --${name}: ${palette.${name}};") colorNames}
    }
  '';
in
{
  config = {
    assertions = [
      {
        assertion = builtins.hasAttr cfg.variant cfg.palettes;
        message = "theme.palette.variant \"${cfg.variant}\" is not defined in theme.palette.palettes.";
      }
    ];

    home.file = lib.mkIf cfg.enable {
      ".cache/wal/colors.json".text = colorsJson;
      ".cache/wal/colors-rofi-dark.rasi".text = rofiColors;
      ".config/waybar/colors.css".text = waybarColors;
    };
  };
}
