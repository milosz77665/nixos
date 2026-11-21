{
  lib,
  ...
}:
{
  options.theme.pywal = {
    enable = lib.mkEnableOption "Pywal (manual wallpaper-to-colors generator that can override the curated palette at runtime)";
  };
}
