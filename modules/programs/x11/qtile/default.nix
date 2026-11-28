{
  lib,
  config,
  ...
}:
{
  options.programs.x11.qtile = {
    enable = lib.mkEnableOption "Qtile (tiling window manager for X11)";

    dotfiles.mode = lib.mkOption {
      type = lib.types.enum [
        "store"
        "live"
      ];
      default = config.core.dotfiles.mode;
      description = "Dotfiles deployment mode for Qtile. Defaults to core.dotfiles.mode.";
    };
  };
}
