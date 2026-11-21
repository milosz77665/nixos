{
  lib,
  ...
}:
{
  options.programs.x11.arandr = {
    enable = lib.mkEnableOption "arandr (graphical interface for xrandr screen configuration)";
  };
}
