{
  lib,
  ...
}:
{
  options.programs.wayland.swaylock = {
    enable = lib.mkEnableOption "swaylock (screen locker for Wayland)";
  };
}
