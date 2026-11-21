{
  lib,
  pkgs,
  vars,
  config,
  ...
}:
let
  cfg = config.programs.tools.flameshot;
in
{
  config = lib.mkIf cfg.enable {
    services.flameshot = {
      enable = true;
      package = pkgs.flameshot;

      settings = {
        General = {
          disabledTrayIcon = true;
          showStartupLaunchMessage = false;
          savePath = "${vars.homeDirectory}/Pictures/Screenshots";
          savePathFixed = true;
        }
        // lib.optionalAttrs config.core.host.isWayland {
          useGrimAdapter = true;
        };
      };
    };

    home.packages = lib.mkIf config.core.host.isWayland [ pkgs.grim ];
  };
}
