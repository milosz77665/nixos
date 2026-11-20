{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.core.c-toolchain;
in
{
  options.core.c-toolchain = {
    enable = lib.mkEnableOption "GCC, GNU Make and pkg-config for compiling native C/C++ code";
  };

  config = lib.mkIf cfg.enable {
    # Needed when editors/plugins compile native code at runtime (e.g. treesitter parsers).
    home.packages = with pkgs; [
      gcc
      gnumake
      pkg-config
    ];
  };
}
