{ lib, config, ... }:
let
  cfg = config.programs.file-managers.nautilus;
in
{
  config = lib.mkIf cfg.enable {
    programs.dconf.enable = true;
  };
}
