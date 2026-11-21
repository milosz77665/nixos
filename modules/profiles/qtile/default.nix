{
  lib,
  config,
  ...
}:
let
  cfg = config.profiles.qtile;
in
{
  options.profiles.qtile = {
    enable = lib.mkEnableOption "the Qtile desktop profile with its X11 session add-ons";
  };

  config = lib.mkIf cfg.enable {
    core.host.display = lib.mkDefault "x11";

    programs = {
      desktop.sddm.enable = lib.mkDefault true;
      launchers.rofi.enable = lib.mkDefault true;
      notifications.dunst.enable = lib.mkDefault true;
      tools.flameshot.enable = lib.mkDefault true;
      x11.arandr.enable = lib.mkDefault true;
      x11.betterlockscreen.enable = lib.mkDefault true;
      x11.feh.enable = lib.mkDefault true;
      x11.picom.enable = lib.mkDefault true;
      x11.qtile.enable = lib.mkDefault true;
      x11.xclip.enable = lib.mkDefault true;
    };
  };
}
