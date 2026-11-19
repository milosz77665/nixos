{
  lib,
  ...
}:
{
  options.programs.launchers.rofi = {
    enable = lib.mkEnableOption "Rofi (application launcher and window switcher for X11 and Wayland)";
  };
}
