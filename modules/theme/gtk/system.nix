{ lib, config, ... }:
let
  cfg = config.theme.gtk;
in
{
  config = lib.mkIf cfg.enable {
    programs.dconf.enable = true;
  };
}
