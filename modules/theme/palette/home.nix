{
  lib,
  pkgs,
  config,
  localLib,
  ...
}:
let
  cfg = config.theme.palette;
  palette = cfg.palettes.${cfg.variant};

  colorNames = map (index: "color${toString index}") (lib.range 0 15);

  template = builtins.toJSON {
    special = {
      background = "{background}";
      foreground = "{foreground}";
      cursor = "{cursor}";
    };
    colors = lib.genAttrs colorNames (colorName: "{${colorName}}");
  };

  colorsPath = "${config.xdg.cacheHome}/wal/colors.json";
  colors = localLib.utils.mkPaletteFile {
    inherit pkgs palette template;
    name = "palette-colors.json";
    target = colorsPath;
  };
in
{
  config = {
    # Written as a regular file instead of a Home Manager symlink so pywal can
    # overwrite it at runtime. The next rebuild copies the palette back.
    # nix-on-droid does not consume colors.json, so it is skipped there.
    home.activation.writePaletteColorsJson = lib.mkIf (
      cfg.enable && config.core.host.kind != "droid"
    ) colors.activation;
  };
}
