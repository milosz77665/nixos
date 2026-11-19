{
  lib,
  config,
  ...
}:
let
  cfg = config.theme.wallpapers;
  wallpaperPath = ./wallpapers + "/${cfg.active}";
in
{
  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = builtins.pathExists wallpaperPath;
        message = "theme.wallpapers.active \"${cfg.active}\" does not exist in the wallpaper collection.";
      }
    ];

    home.file = {
      "wallpapers" = {
        source = ./wallpapers;
        recursive = true;
      };
      ".cache/wal/wallpaper".text = "${config.home.homeDirectory}/wallpapers/${cfg.active}";
    };
  };
}
