{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.category.program;
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    home.packages = [ pkgs.program ];

    # Link static files from ./dotfiles here when the program needs them.
  };
}
