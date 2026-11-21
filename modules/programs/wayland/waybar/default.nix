{
  lib,
  ...
}:
{
  options.programs.wayland.waybar = {
    enable = lib.mkEnableOption "Waybar (highly customizable status bar for Wayland)";
  };
}
