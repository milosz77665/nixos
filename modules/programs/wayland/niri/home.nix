{
  lib,
  pkgs,
  config,
  localLib,
  vars,
  ...
}:
let
  cfg = config.programs.wayland.niri;
in
{
  # nix-on-droid has no Wayland session, so there is nothing useful to install.
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux && config.core.host.kind != "droid") {
    # system.nix only applies on NixOS, but home.nix still installs the
    # dotfiles on standalone Home Manager when the display matches.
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

    xdg.configFile."niri".source = localLib.utils.mkDotfilesSource {
      inherit config vars;
      source = ./dotfiles;
      mode = cfg.dotfiles.mode;
    };
  };
}
