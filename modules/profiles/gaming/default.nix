{
  lib,
  config,
  ...
}:
let
  cfg = config.profiles.gaming;
in
{
  options.profiles.gaming = {
    enable = lib.mkEnableOption "the gaming profile with game launchers and compatibility tools";
  };

  config = lib.mkIf cfg.enable {
    programs = {
      gaming.heroic.enable = lib.mkDefault true;
      gaming.lutris.enable = lib.mkDefault true;
      gaming.steam.enable = lib.mkDefault true;
      gaming.wine.enable = lib.mkDefault true;
    };
  };
}
