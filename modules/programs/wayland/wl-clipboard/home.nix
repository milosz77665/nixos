{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.wayland.wl-clipboard;
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    home.packages = with pkgs; [
      wl-clipboard
    ];
  };
}
