{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.gaming.lutris;
in
{
  # Lutris only supports x86_64.
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux && pkgs.stdenv.hostPlatform.isx86_64) {
    programs.lutris.enable = true;
  };
}
