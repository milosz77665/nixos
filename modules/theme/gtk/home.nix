{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.theme.gtk;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};

  channel = offset: (lib.fromHexString (builtins.substring offset 2 palette.background)) / 255.0;
  luminance = 0.2126 * (channel 1) + 0.7152 * (channel 3) + 0.0722 * (channel 5);
  colorScheme = if luminance < 0.5 then "dark" else "light";

  accentCss = ''
    @define-color accent_color ${palette.color4};
    @define-color accent_bg_color ${palette.color4};
    @define-color accent_fg_color ${palette.background};
    @define-color destructive_color ${palette.color1};
    @define-color destructive_bg_color ${palette.color1};
    @define-color destructive_fg_color ${palette.background};
    @define-color success_color ${palette.color2};
    @define-color success_bg_color ${palette.color2};
    @define-color success_fg_color ${palette.background};
    @define-color warning_color ${palette.color3};
    @define-color warning_bg_color ${palette.color3};
    @define-color warning_fg_color ${palette.background};
  '';
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux) {
    assertions = [
      {
        assertion = config.theme.fonts.enable;
        message = "theme.gtk requires theme.fonts.enable.";
      }
      {
        assertion = config.theme.icons.enable;
        message = "theme.gtk requires theme.icons.enable.";
      }
    ];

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

      gtk3.extraCss = accentCss;
      gtk4.extraCss = accentCss;
    };

    dconf.settings = {
      "org/gnome/desktop/interface" = {
        color-scheme = if colorScheme == "dark" then "prefer-dark" else "prefer-light";
      };
    };
  };
}
