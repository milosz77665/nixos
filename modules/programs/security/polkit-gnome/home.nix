{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.security.polkit-gnome;
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    services.polkit-gnome.enable = true;
  };
}
