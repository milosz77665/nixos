{
  lib,
  config,
  localLib,
  vars,
  ...
}:
let
  cfg = config.programs.cli-tools.starship;
in
{
  config = lib.mkIf cfg.enable {
    programs.starship = {
      enable = true;
      enableBashIntegration = true;
    };

    xdg.configFile."starship.toml".source = localLib.utils.mkDotfilesSource {
      inherit config vars;
      source = ./dotfiles/starship.toml;
      mode = cfg.dotfiles.mode;
    };
  };
}
