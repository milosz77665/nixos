{
  lib,
  config,
  ...
}:
{
  options.programs.cli-tools.starship = {
    enable = lib.mkEnableOption "Starship (cross-shell customizable prompt)";

    dotfiles.mode = lib.mkOption {
      type = lib.types.enum [
        "store"
        "live"
      ];
      default = config.core.dotfiles.mode;
      description = "Dotfiles deployment mode for Starship. Defaults to core.dotfiles.mode.";
    };
  };
}
