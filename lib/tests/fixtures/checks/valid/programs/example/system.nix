{ lib, config, ... }:
{
  config = lib.mkIf config.programs.example.enable {
    programs.example.label = "system";
    services.example.enable = true;
  };
}
