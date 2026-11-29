{ lib, ... }:
{
  options.programs.from-default.enable = lib.mkEnableOption "the default-file example";
  config.programs.other.enable = true;
}
