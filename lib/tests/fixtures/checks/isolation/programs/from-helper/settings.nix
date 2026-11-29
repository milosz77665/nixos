{ lib, config, ... }:
{
  config = lib.mkIf config.programs.from-helper.enable {
    programs.other.enable = true;
  };
}
