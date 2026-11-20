{
  lib,
  config,
  ...
}:
let
  cfg = config.profiles.x11;
in
{
  options.profiles.x11 = {
    enable = lib.mkEnableOption "the X11 desktop profile with Qtile and its session add-ons";
  };

  config = lib.mkIf cfg.enable {
    # core.display-server is derived from this profile in modules/core/display-server.nix.
    theme.palette.enable = true;

    programs = {
      desktop.sddm.enable = true;
      launchers.rofi.enable = true;
      notifications.dunst.enable = true;
      tools.flameshot.enable = true;
      wm-x11.arandr.enable = true;
      wm-x11.betterlockscreen.enable = true;
      wm-x11.feh.enable = true;
      wm-x11.picom.enable = true;
      wm-x11.qtile.enable = true;
      wm-x11.xclip.enable = true;
    };
  };
}
