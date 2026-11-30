{
  lib,
  config,
  ...
}:
let
  cfg = config.programs.ai.ollama;
in
{
  config = lib.mkIf cfg.enable {
    services.ollama = {
      enable = true;
      package = cfg.package;
    };
  };
}
