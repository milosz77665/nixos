{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.notifications.dunst;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    assertions = [
      {
        assertion = config.theme.fonts.enable;
        message = "programs.notifications.dunst requires theme.fonts.enable.";
      }
      {
        assertion = config.theme.palette.enable;
        message = "programs.notifications.dunst requires theme.palette.enable.";
      }
    ];

    services.dunst = {
      enable = true;
      settings = {
        global = {
          offset = "(10,50)";
          origin = "top-right";
          transparency = 10;
          frame_color = palette.color4;
          separator_color = palette.color4;
          font = "${config.theme.fonts.monospace.name} 10";
        };
      };
    };
  };
}
