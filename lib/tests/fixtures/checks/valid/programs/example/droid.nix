{ lib, config, ... }:
{
  config = lib.mkIf config.programs.example.enable {
    programs.example.label = "droid";
    terminal.colors.background = "#000000";
  };
}
