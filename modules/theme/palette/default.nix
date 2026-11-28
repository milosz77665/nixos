{
  lib,
  ...
}:
let
  colorOption =
    description:
    lib.mkOption {
      type = lib.types.strMatching "#[0-9a-fA-F]{6}";
      inherit description;
    };

  colorNames = map (index: "color${toString index}") (lib.range 0 15);

  paletteType = lib.types.submodule {
    options = {
      background = colorOption "Background color of the palette.";
      foreground = colorOption "Foreground color of the palette.";
      cursor = colorOption "Cursor color of the palette.";
    }
    // lib.genAttrs colorNames (name: colorOption "Palette ${name} color.");
  };

  blueberry-banana = {
    background = "#191328";
    foreground = "#cccccc";
    cursor = "#f6eb61";
    color0 = "#191328";
    color1 = "#e05561";
    color2 = "#42a36b";
    color3 = "#f6eb61";
    color4 = "#22a2c9";
    color5 = "#8f5da8";
    color6 = "#22a2c9";
    color7 = "#cccccc";
    color8 = "#392a48";
    color9 = "#ff6e7a";
    color10 = "#5cdb87";
    color11 = "#fffa8c";
    color12 = "#4bbedb";
    color13 = "#b48ac9";
    color14 = "#4bbedb";
    color15 = "#ffffff";
  };

  espresso = {
    background = "#1a1310";
    foreground = "#e6d3b3";
    cursor = "#d9a441";
    color0 = "#1a1310";
    color1 = "#c45c4a";
    color2 = "#8f9b52";
    color3 = "#d9a441";
    color4 = "#b07a45";
    color5 = "#a06a8a";
    color6 = "#7d9c93";
    color7 = "#d8c6a8";
    color8 = "#4a3a2e";
    color9 = "#e07a66";
    color10 = "#a8b56a";
    color11 = "#f0c66b";
    color12 = "#cf9a62";
    color13 = "#c08aa5";
    color14 = "#97b6ac";
    color15 = "#fff0dd";
  };

  midnight = {
    background = "#0f1720";
    foreground = "#c8d6e5";
    cursor = "#64b5f6";
    color0 = "#0f1720";
    color1 = "#d06b6b";
    color2 = "#6fae7e";
    color3 = "#64b5f6";
    color4 = "#4f9bd9";
    color5 = "#8a7fc4";
    color6 = "#5fb3b3";
    color7 = "#c8d6e5";
    color8 = "#2b3a4a";
    color9 = "#e88a8a";
    color10 = "#8fc79a";
    color11 = "#8fd0ff";
    color12 = "#7ab8e8";
    color13 = "#a99ede";
    color14 = "#7fd0d0";
    color15 = "#f0f6ff";
  };

  defaultPalettes = {
    inherit
      blueberry-banana
      espresso
      midnight
      ;
  };
in
{
  options.theme.palette = {
    enable = lib.mkEnableOption "a curated color palette for the desktop (launcher, bar, notifications, terminal and GTK accents)";

    variant = lib.mkOption {
      # Intentionally limited to the built-in names; custom palettes added via
      # theme.palette.palettes cannot be selected as the variant.
      type = lib.types.enum (builtins.attrNames defaultPalettes);
      default = "blueberry-banana";
      description = "Color palette used on this host. Must be one of the names from theme.palette.palettes.";
    };

    palettes = lib.mkOption {
      type = lib.types.attrsOf paletteType;
      default = { };
      description = "Curated color palettes (background, foreground, cursor and 16 ANSI colors) available for theme.palette.variant.";
    };
  };

  # Per-field defaults keep the remaining built-in colors when a palette is
  # only partially overridden.
  # Field-level defaults keep the remaining colors when a palette is only
  # partially overridden.
  config.theme.palette.palettes = lib.mapAttrs (
    _name: palette: lib.mapAttrs (_field: lib.mkOptionDefault) palette
  ) defaultPalettes;
}
