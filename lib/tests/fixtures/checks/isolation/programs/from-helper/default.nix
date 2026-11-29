{ lib, ... }:
{
  imports = [ ./settings.nix ];
  options.programs.from-helper.enable = lib.mkEnableOption "the imported-file example";
}
