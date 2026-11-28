{
  lib,
  config,
  ...
}:
{
  options.programs.wayland.waybar = {
    enable = lib.mkEnableOption "Waybar (highly customizable status bar for Wayland)";

    dotfiles.mode = lib.mkOption {
      type = lib.types.enum [
        "store"
        "live"
      ];
      default = config.core.dotfiles.mode;
      description = "Dotfiles deployment mode for Waybar. Defaults to core.dotfiles.mode.";
    };
  };
}
