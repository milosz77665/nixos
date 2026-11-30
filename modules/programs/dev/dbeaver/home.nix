{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.dev.dbeaver;
in
{
  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.dbeaver-bin ];
  };
}
