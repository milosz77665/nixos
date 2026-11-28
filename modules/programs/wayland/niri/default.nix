{
  lib,
  config,
  ...
}:
{
  options.programs.wayland.niri = {
    enable = lib.mkEnableOption "Niri (scrollable-tiling Wayland compositor)";

    dotfiles.mode = lib.mkOption {
      type = lib.types.enum [
        "store"
        "live"
      ];
      default = config.core.dotfiles.mode;
      description = "Dotfiles deployment mode for Niri. Defaults to core.dotfiles.mode.";
    };
  };
}
