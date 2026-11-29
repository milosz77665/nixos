{ lib, ... }:
{
  options.programs.from-target.enable = lib.mkEnableOption "the target-file example";
}
