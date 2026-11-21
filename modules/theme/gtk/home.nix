{
  lib,
  pkgs,
  config,
  localLib,
  ...
}:
let
  cfg = config.theme.gtk;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};

  channel = offset: (lib.fromHexString (builtins.substring offset 2 palette.background)) / 255.0;
  luminance = 0.2126 * (channel 1) + 0.7152 * (channel 3) + 0.0722 * (channel 5);
  colorScheme = if luminance < 0.5 then "dark" else "light";

  template = ''
    @define-color accent_color {color4};
    @define-color accent_bg_color {color4};
    @define-color accent_fg_color {background};
    @define-color destructive_color {color1};
    @define-color destructive_bg_color {color1};
    @define-color destructive_fg_color {background};
    @define-color success_color {color2};
    @define-color success_bg_color {color2};
    @define-color success_fg_color {background};
    @define-color warning_color {color3};
    @define-color warning_bg_color {color3};
    @define-color warning_fg_color {background};
  '';

  colorsPath = "${config.xdg.cacheHome}/wal/colors-gtk.css";
  colors = localLib.utils.mkPaletteFile {
    inherit pkgs palette template;
    name = "colors-gtk.css";
    target = colorsPath;
  };
  colorsImport = ''@import url("file://${colorsPath}");'';
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    gtk = {
      enable = true;

      inherit colorScheme;

      theme = {
        name = "Dracula";
        package = pkgs.dracula-theme;
      };

      iconTheme = {
        name = config.theme.icons.name;
        package = config.theme.icons.package;
      };

      font = {
        name = config.theme.fonts.monospace.name;
        size = 11;
        package = config.theme.fonts.monospace.package;
      };

      gtk3.extraCss = colorsImport;
      gtk4.extraCss = colorsImport;
    };

    dconf.settings = {
      "org/gnome/desktop/interface" = {
        color-scheme = if colorScheme == "dark" then "prefer-dark" else "prefer-light";
      };
    };

    xdg.configFile = {
      # Installed for pywal when it is used; it does not depend on the pywal
      # module being enabled.
      "wal/templates/colors-gtk.css".text = template;
    };

    home.activation.writeGtkPaletteColors = lib.mkIf config.theme.palette.enable colors.activation;
  };
}
