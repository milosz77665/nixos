{
  lib,
  ...
}:
{
  options.programs.x11.picom = {
    enable = lib.mkEnableOption "Picom (compositor for X11 with blur and transparency)";
  };
}
