{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.cli-tools.lazygit;
in
{
  config = lib.mkIf cfg.enable {
    programs.lazygit = {
      enable = true;
      enableBashIntegration = true;
      shellWrapperName = "lg";

      settings = {
        os.editPreset = lib.mkIf config.programs.dev.neovim.enable "nvim";

        gui = {
          nerdFontsVersion = "3";
          showNumstatInFilesView = true;
          showRandomTip = false;
        };

        update.method = "never";

        git.diffRenderers = [
          {
            name = "delta";
            command = "${lib.getExe pkgs.delta} --{{colorScheme}} --paging=never";
          }
          {
            name = "git";
            type = "rawGit";
          }
        ];
      };
    };
  };
}
