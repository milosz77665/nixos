{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.launchers.rofi;
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    assertions = [
      {
        assertion = config.theme.palette.enable || config.theme.pywal.enable;
        message = "programs.launchers.rofi requires theme.palette.enable or theme.pywal.enable.";
      }
    ];

    programs.rofi.enable = true;
    xdg.configFile."rofi".source = ./dotfiles;
  };
}
