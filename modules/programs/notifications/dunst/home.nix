{
  lib,
  pkgs,
  config,
  localLib,
  ...
}:
let
  cfg = config.programs.notifications.dunst;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};

  pywalTemplate = ''
    [global]
    frame_color = "{color4}"
    separator_color = "{color4}"
  '';

  colorsPath = "${config.xdg.cacheHome}/wal/dunst-colors.conf";
  colors = localLib.utils.mkPaletteFile {
    inherit pkgs palette;
    name = "dunst-colors.conf";
    target = colorsPath;
    template = ''
      [global]
      frame_color = "{color4}"
      separator_color = "{color4}"
    '';
  };
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    services.dunst = {
      enable = true;
      settings = {
        global = {
          offset = "(10,50)";
          origin = "top-right";
          transparency = 10;
          font = "${config.theme.fonts.monospace.name} 10";
        };
      };
    };

    xdg.configFile = {
      # Dunst reads drop-ins from dunstrc.d. The drop-in is a stable symlink
      # to a mutable file shared with pywal.
      "dunst/dunstrc.d/99-colors.conf".source = config.lib.file.mkOutOfStoreSymlink colorsPath;
      # Installed for pywal when it is used; it does not depend on the pywal
      # module being enabled.
      "wal/templates/dunst-colors.conf".text = pywalTemplate;
    };

    home.activation.writeDunstPaletteColors = lib.mkIf config.theme.palette.enable colors.activation;
  };
}
