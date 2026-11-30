{
  lib,
  ...
}:
{
  options.programs.dev.dbeaver = {
    enable = lib.mkEnableOption "DBeaver Community (graphical database client)";
  };
}
