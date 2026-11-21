{
  lib,
  pkgs,
  config,
  localLib,
  ...
}:
let
  cfg = config.programs.wm-wayland.fuzzel;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};
  hex = color: "${lib.removePrefix "#" color}ff";
  fuzzelPalette = lib.mapAttrs (_: hex) palette;

  colorsPath = "${config.xdg.cacheHome}/wal/colors-fuzzel.ini";
  colors = localLib.utils.mkPaletteFile {
    inherit pkgs;
    palette = fuzzelPalette;
    name = "fuzzel-colors.ini";
    target = colorsPath;
    template = ''
      [colors]
      background={background}
      prompt={foreground}
      text={foreground}
      placeholder={foreground}
      input={foreground}
      match={cursor}
      selection={color8}
      selection-text={color15}
      selection-match={cursor}
      border={color4}
    '';
  };
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    assertions = [
      {
        assertion = config.core.host.display == "wayland";
        message = "programs.wm-wayland.fuzzel requires core.host.display = \"wayland\".";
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
          include = colorsPath;
        };
        border = {
          width = 2;
          radius = 12;
        };
      };
    };

    # Shared with pywal so the last writer wins.
    home.activation.writeFuzzelPaletteColors = lib.mkIf config.theme.palette.enable colors.activation;
  };
}
