{
  lib,
  pkgs,
  config,
  localLib,
  ...
}:
let
  cfg = config.programs.launchers.rofi;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};

  colorsPath = "${config.xdg.cacheHome}/wal/colors-rofi-dark.rasi";
  colors = localLib.utils.mkPaletteFile {
    inherit pkgs palette;
    name = "rofi-colors.rasi";
    target = colorsPath;
    template = ''
      * {
          background:                     {background};
          foreground:                     {foreground};
          normal-background:              {background};
          normal-foreground:              {foreground};
          alternate-normal-background:    {color8};
          alternate-normal-foreground:    {foreground};
          selected-normal-background:     {color4};
          selected-normal-foreground:     {background};
          active-background:              {color2};
          active-foreground:              {background};
          urgent-background:              {color1};
          urgent-foreground:              {background};
          selected-active-background:     {color6};
          selected-active-foreground:     {foreground};
          selected-urgent-background:     {color9};
          selected-urgent-foreground:     {foreground};
      }
    '';
  };
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    programs.rofi.enable = true;
    xdg.configFile."rofi".source = ./dotfiles;

    # Shared with pywal so the last writer wins. The rofi dotfiles import this
    # path directly, so no Home Manager-owned color file can pin it to the store.
    home.activation.writeRofiPaletteColors = lib.mkIf config.theme.palette.enable colors.activation;
  };
}
