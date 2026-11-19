{
  lib,
  ...
}:
{
  options.theme.wallpapers = {
    enable = lib.mkEnableOption "the wallpaper collection and the active wallpaper used by the desktop";

    active = lib.mkOption {
      type = lib.types.str;
      default = "fog.jpg";
      example = "lake.jpg";
      description = "Wallpaper file from the collection that the desktop session displays when it starts.";
    };
  };
}
