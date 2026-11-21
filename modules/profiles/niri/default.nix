{
  lib,
  config,
  ...
}:
let
  cfg = config.profiles.niri;
in
{
  options.profiles.niri = {
    enable = lib.mkEnableOption "the Niri desktop profile with its Wayland session add-ons";
  };

  config = lib.mkIf cfg.enable {
    core.host.display = lib.mkDefault "wayland";

    programs = {
      desktop.sddm.enable = lib.mkDefault true;
      notifications.dunst.enable = lib.mkDefault true;
      tools.flameshot.enable = lib.mkDefault true;
      wayland.fuzzel.enable = lib.mkDefault true;
      wayland.niri.enable = lib.mkDefault true;
      wayland.ozone-fix.enable = lib.mkDefault true;
      wayland.swaybg.enable = lib.mkDefault true;
      wayland.swaylock.enable = lib.mkDefault true;
      wayland.swaync.enable = lib.mkDefault true;
      wayland.waybar.enable = lib.mkDefault true;
      wayland.wdisplays.enable = lib.mkDefault true;
      wayland.wl-clipboard.enable = lib.mkDefault true;
    };
  };
}
