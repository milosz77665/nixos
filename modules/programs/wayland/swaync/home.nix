{
  lib,
  pkgs,
  config,
  localLib,
  ...
}:
let
  cfg = config.programs.wayland.swaync;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};

  template = ''
    @define-color background {background};
    @define-color foreground {foreground};
    @define-color accent {color4};
    @define-color muted {color8};
    @define-color urgent {color1};
    @define-color warning {color3};
    @define-color success {color2};

    * {
        font-family: "${config.theme.fonts.monospace.name}";
        font-size: 11px;
    }

    .notification-row {
        outline: none;
    }

    .notification-row:focus,
    .notification-row:hover {
        background: @muted;
    }

    .notification {
        background: @background;
        color: @foreground;
        border: 1px solid @accent;
        border-radius: 8px;
        margin: 4px 8px;
        padding: 8px;
    }

    .notification-content {
        background: transparent;
        padding: 4px;
    }

    .summary {
        color: @foreground;
        font-weight: bold;
    }

    .body {
        color: @foreground;
    }

    .time {
        color: @muted;
    }

    .close-button {
        color: @muted;
    }

    .close-button:hover {
        color: @urgent;
    }

    .notification.critical {
        border-color: @urgent;
    }

    .notification.low {
        border-color: @muted;
    }

    .notification.normal {
        border-color: @accent;
    }

    .control-center {
        background: @background;
        color: @foreground;
        border: 1px solid @accent;
        border-radius: 12px;
    }

    .control-center-list {
        background: transparent;
    }

    .widget-title {
        color: @foreground;
        font-weight: bold;
    }

    .widget-title > button {
        background: @muted;
        color: @foreground;
        border: 1px solid @accent;
    }

    .widget-title > button:hover {
        background: @accent;
        color: @background;
    }
  '';

  colorsPath = "${config.xdg.cacheHome}/wal/swaync-style.css";
  colors = localLib.utils.mkPaletteFile {
    inherit pkgs palette template;
    name = "swaync-style.css";
    target = colorsPath;
  };
in
{
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux && config.core.host.kind != "droid") {
    assertions = [
      {
        assertion = config.core.host.display == "wayland";
        message = "programs.wayland.swaync requires core.host.display = \"wayland\".";
      }
    ];

    services.swaync.enable = true;

    xdg.configFile = {
      "swaync/style.css".source = config.lib.file.mkOutOfStoreSymlink colorsPath;
      # Installed for pywal when it is used; it does not depend on the pywal
      # module being enabled.
      "wal/templates/swaync-style.css".text = template;
    };

    home.activation.writeSwayncPaletteColors = lib.mkIf config.theme.palette.enable colors.activation;
  };
}
