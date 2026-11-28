{
  lib,
  config,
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

    xdg.configFile."starship.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${vars.repoPath}/modules/programs/cli-tools/starship/dotfiles/starship.toml";
  };
}
