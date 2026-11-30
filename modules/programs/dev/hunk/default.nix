{
  lib,
  ...
}:
{
  options.programs.dev.hunk = {
    enable = lib.mkEnableOption "Hunk (graphical Git client)";
  };
}
