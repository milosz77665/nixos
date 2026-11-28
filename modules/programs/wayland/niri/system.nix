{
  lib,
  config,
  ...
}:
let
  cfg = config.programs.wayland.niri;
in
{
  config = lib.mkIf cfg.enable {
    programs.niri.enable = true;
  };
}
