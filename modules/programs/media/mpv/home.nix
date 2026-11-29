{
  lib,
  pkgs,
  pkgsUnstable,
  config,
  ...
}:
let
  cfg = config.programs.media.mpv;
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    home.packages = [
      (pkgs.mpv.override {
        # Stable yt-dlp pulls in a Deno/rusty-v8 build that fails during GN generation.
        # Keep mpv stable and retain YouTube support using unstable's yt-dlp.
        yt-dlp = pkgsUnstable.yt-dlp;
      })
    ];
  };
}
