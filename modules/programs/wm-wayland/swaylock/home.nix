{
  lib,
  pkgs,
  config,
  localLib,
  ...
}:
let
  cfg = config.programs.wm-wayland.swaylock;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};
  swaylockPalette = lib.mapAttrs (_: color: lib.removePrefix "#" color) palette;

  pywalTemplate = ''
    color={background.strip}
    indicator-radius=100
    indicator-thickness=7
    inside-clear-color={background.strip}
    inside-color={background.strip}
    inside-wrong-color={background.strip}
    key-hl-color={cursor.strip}
    line-color=00000000
    ring-clear-color={color4.strip}
    ring-color={color8.strip}
    ring-wrong-color={color1.strip}
    text-color={foreground.strip}
  '';

  colorsPath = "${config.xdg.cacheHome}/wal/swaylock-config";
  colors = localLib.utils.mkPaletteFile {
    inherit pkgs;
    palette = swaylockPalette;
    name = "swaylock-config";
    target = colorsPath;
    template = ''
      color={background}
      indicator-radius=100
      indicator-thickness=7
      inside-clear-color={background}
      inside-color={background}
      inside-wrong-color={background}
      key-hl-color={cursor}
      line-color=00000000
      ring-clear-color={color4}
      ring-color={color8}
      ring-wrong-color={color1}
      text-color={foreground}
    '';
  };
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    programs.swaylock = {
      enable = true;
      package = pkgs.swaylock-effects;
      # The full config is provided through the shared mutable file below so
      # pywal can replace it at runtime.
      settings = { };
    };

    xdg.configFile = {
      "swaylock/config".source = config.lib.file.mkOutOfStoreSymlink colorsPath;
      # Installed for pywal when it is used; it does not depend on the pywal
      # module being enabled.
      "wal/templates/swaylock-config".text = pywalTemplate;
    };

    home.activation.writeSwaylockPaletteColors = lib.mkIf config.theme.palette.enable colors.activation;
  };
}
