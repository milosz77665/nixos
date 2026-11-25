{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.gaming.heroic;
in
{
  # Heroic depends on the 32-bit x86 package set.
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux && pkgs.stdenv.hostPlatform.isx86_64) {
    home.packages = with pkgs; [
      heroic
    ];
  };
}
