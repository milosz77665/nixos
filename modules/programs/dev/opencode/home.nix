{
  lib,
  pkgsUnstable,
  config,
  ...
}:
let
  cfg = config.programs.dev.opencode;
in
{
  config = lib.mkIf cfg.enable {
    programs.opencode = {
      enable = true;
      package = pkgsUnstable.opencode;
    };
  };
}
