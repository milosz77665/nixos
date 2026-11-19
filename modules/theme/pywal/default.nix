{
  lib,
  ...
}:
{
  options.theme.pywal = {
    enable = lib.mkEnableOption "Pywal (manual wallpaper-to-colors generator, optional and independent from the curated palette)";
  };
}
