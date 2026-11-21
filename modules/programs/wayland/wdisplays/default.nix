{
  lib,
  ...
}:
{
  options.programs.wayland.wdisplays = {
    enable = lib.mkEnableOption "wdisplays (graphical display configuration tool for Wayland)";
  };
}
