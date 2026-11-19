{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.wm-wayland.waybar;
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    assertions = [
      {
        assertion = config.core.display-server == "wayland";
        message = "programs.wm-wayland.waybar requires core.display-server = \"wayland\".";
      }
      {
        assertion = config.theme.palette.enable;
        message = "programs.wm-wayland.waybar requires theme.palette.enable.";
      }
    ];

    home.packages = with pkgs; [
      blueman
      networkmanagerapplet
      pavucontrol
      swaynotificationcenter
    ];

    programs.waybar = {
      enable = true;
    };

    xdg.configFile = {
      "waybar/config.jsonc".source = ./dotfiles/config.jsonc;
      "waybar/style.css".source = ./dotfiles/style.css;
    };
  };
}
