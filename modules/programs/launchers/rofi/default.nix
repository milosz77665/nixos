{
  lib,
  config,
  ...
}:
{
  options.programs.launchers.rofi = {
    enable = lib.mkEnableOption "Rofi (application launcher and window switcher for X11 and Wayland)";

    dotfiles.mode = lib.mkOption {
      type = lib.types.enum [
        "store"
        "live"
      ];
      default = config.core.dotfiles.mode;
      description = "Dotfiles deployment mode for Rofi. Defaults to core.dotfiles.mode.";
    };
  };
}
