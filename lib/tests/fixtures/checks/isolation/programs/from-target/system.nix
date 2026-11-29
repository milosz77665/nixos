{ lib, config, ... }:
{
  config = lib.mkIf config.programs.from-target.enable {
    programs.other.enable = true;
  };
}
