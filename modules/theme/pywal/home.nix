{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.theme.pywal;
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    assertions = [
      {
        assertion = !config.theme.palette.enable;
        message = "theme.pywal and theme.palette both write ~/.cache/wal/colors.json; enable only one of them.";
      }
    ];

    programs.pywal.enable = true;
  };
}
