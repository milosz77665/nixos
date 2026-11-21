{
  lib,
  ...
}:
{
  options.programs.wayland.niri = {
    enable = lib.mkEnableOption "Niri (scrollable-tiling Wayland compositor)";
  };
}
