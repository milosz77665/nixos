{
  lib,
  pkgsQtile,
  config,
  ...
}:
let
  cfg = config.programs.x11.qtile;
in
{
  config = lib.mkIf cfg.enable {
    programs.gdk-pixbuf.modulePackages = [ pkgsQtile.librsvg ];

    services.xserver = {
      enable = true;
      windowManager.qtile = {
        enable = true;
        package = pkgsQtile.python3.pkgs.qtile;
        extraPackages =
          python3Packages: with python3Packages; [
            qtile-extras
            psutil
            pywal
            xcffib
            dbus-fast
          ];
      };
    };
  };
}
