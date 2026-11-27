{
  lib,
  config,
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

    xdg.configFile."starship.toml".source = ./dotfiles/starship.toml;
  };
}
