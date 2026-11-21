{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.theme.pywal;
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    # Palette and pywal intentionally share pywal's cache paths. Whichever
    # writer ran last wins: rebuild copies palette files, while running `wal`
    # overwrites them with wallpaper-derived colors.
    programs.pywal.enable = true;
  };
}
