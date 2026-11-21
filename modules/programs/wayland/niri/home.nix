{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.wayland.niri;
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    assertions = [
      {
        assertion = config.core.host.display == "wayland";
        message = "programs.wayland.niri requires core.host.display = \"wayland\".";
      }
    ];

    home.packages = with pkgs; [
      niri
      psmisc
      brightnessctl
      wireplumber
      playerctl
    ];

    xdg.configFile."niri" = {
      source = ./dotfiles;
      recursive = true;
    };
  };
}
