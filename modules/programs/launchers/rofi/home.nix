{
  lib,
  pkgs,
  config,
  localLib,
  vars,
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
  # nix-on-droid has no desktop session, so there is nothing useful to install.
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux && config.core.host.kind != "droid") {
    # system.nix only applies on NixOS, but home.nix still installs the
    # dotfiles on standalone Home Manager when a graphical session exists.
    assertions = [
      {
        assertion = config.core.host.display != "none";
        message = "programs.launchers.rofi requires a graphical session (core.host.display must not be \"none\").";
      }
    ];

    programs.rofi.enable = true;
    # The dotfiles own config.rasi, including live directory links.
    home.file.${config.programs.rofi.configPath}.enable = false;
    xdg.configFile."rofi".source = localLib.utils.mkDotfilesSource {
      inherit config vars;
      source = ./dotfiles;
      mode = cfg.dotfiles.mode;
    };

    # Shared with pywal so the last writer wins. The rofi dotfiles import this
    # path directly, so no Home Manager-owned color file can pin it to the store.
    home.activation.writeRofiPaletteColors = lib.mkIf config.theme.palette.enable colors.activation;
  };
}
