{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.gaming.wine;
in
{
  # Wine depends on the 32-bit x86 package set.
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux && pkgs.stdenv.hostPlatform.isx86_64) {
    home.packages = with pkgs; [
      wine
      winetricks
    ];
  };
}
