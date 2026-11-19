{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.wm-wayland.swaylock;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};
  hex = color: lib.removePrefix "#" color;
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    programs.swaylock = {
      enable = true;
      package = pkgs.swaylock-effects;

      settings = {
        indicator-idle-visible = false;
        indicator-radius = 100;
        indicator-thickness = 7;

        color = hex palette.background;
        ring-color = hex palette.color8;
        key-hl-color = hex palette.cursor;
        text-color = hex palette.foreground;

        line-color = "00000000";
        inside-color = hex palette.background;
        inside-clear-color = hex palette.background;
        ring-clear-color = hex palette.color4;

        inside-wrong-color = hex palette.background;
        ring-wrong-color = hex palette.color1;
      };
    };
  };
}
