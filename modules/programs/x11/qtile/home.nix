{
  lib,
  pkgs,
  config,
  localLib,
  vars,
  ...
}:
let
  cfg = config.programs.x11.qtile;
in
{
  # nix-on-droid has no X11 session, so there is nothing useful to install.
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux && config.core.host.kind != "droid") {
    # system.nix only applies on NixOS, but home.nix still installs the
    # dotfiles on standalone Home Manager when the display matches.
    assertions = [
      {
        assertion = config.core.host.display == "x11";
        message = "programs.x11.qtile requires core.host.display = \"x11\".";
      }
    ];

    home.packages = with pkgs; [
      acpi
      alsa-utils
      brightnessctl
      iproute2
      psmisc
      xinput
    ];

    xdg.configFile."qtile".source = localLib.utils.mkDotfilesSource {
      inherit config vars;
      source = ./dotfiles;
      mode = cfg.dotfiles.mode;
    };
  };
}
