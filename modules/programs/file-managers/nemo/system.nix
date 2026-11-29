{ lib, config, ... }:
let
  cfg = config.programs.file-managers.nemo;
in
{
  config = lib.mkIf cfg.enable {
    programs.dconf.enable = true;
  };
}
