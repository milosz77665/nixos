{
  lib,
  config,
  ...
}:
let
  cfg = config.profiles.dev;
in
{
  options.profiles.dev = {
    enable = lib.mkEnableOption "the development profile with everyday CLI and editor tools";
  };

  config = lib.mkIf cfg.enable {
    programs = {
      cli-tools.atuin.enable = lib.mkDefault true;
      cli-tools.lazygit.enable = lib.mkDefault true;
      cli-tools.yazi.enable = lib.mkDefault true;
      dev.git.enable = lib.mkDefault true;
      dev.neovim.enable = lib.mkDefault true;
      shells.bash.enable = lib.mkDefault true;
    };
  };
}
