{
  lib,
  ...
}:
{
  options.programs.wayland.swaybg = {
    enable = lib.mkEnableOption "swaybg (wallpaper utility for Wayland)";
  };
}
