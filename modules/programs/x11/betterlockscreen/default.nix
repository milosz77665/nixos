{
  lib,
  ...
}:
{
  options.programs.x11.betterlockscreen = {
    enable = lib.mkEnableOption "Betterlockscreen (lock screen utility for X11)";
  };
}
