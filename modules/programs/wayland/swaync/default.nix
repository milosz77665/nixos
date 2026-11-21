{
  lib,
  ...
}:
{
  options.programs.wayland.swaync = {
    enable = lib.mkEnableOption "SwayNotificationCenter (notification daemon for Wayland)";
  };
}
