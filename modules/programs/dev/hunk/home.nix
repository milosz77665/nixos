{
  lib,
  pkgsUnstable,
  config,
  ...
}:
let
  cfg = config.programs.dev.hunk;
in
{
  config = lib.mkIf cfg.enable {
    # Hunk is not available in the pinned stable package set.
    home.packages = [ pkgsUnstable.hunk ];
  };
}
