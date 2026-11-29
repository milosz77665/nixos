{
  lib,
  pkgs,
  config,
  localLib,
  vars,
  ...
}:
let
  cfg = config.programs.wayland.waybar;
  palette = config.theme.palette.palettes.${config.theme.palette.variant};

  colorNames = map (index: "color${toString index}") (lib.range 0 15);

  # Matches pywal's built-in waybar template, which uses GTK 3 color syntax.
  colorsPath = "${config.xdg.cacheHome}/wal/colors-waybar.css";
  colors = localLib.utils.mkPaletteFile {
    inherit pkgs palette;
    name = "colors-waybar.css";
    target = colorsPath;
    template = ''
      @define-color background {background};
      @define-color foreground {foreground};
      @define-color cursor {cursor};
      ${lib.concatMapStringsSep "\n" (colorName: "@define-color ${colorName} {${colorName}};") colorNames}
    '';
  };
in
{
  # nix-on-droid has no Wayland session, so there is nothing useful to install.
  config = lib.mkIf (cfg.enable && pkgs.stdenv.isLinux && config.core.host.kind != "droid") {
    # system.nix only applies on NixOS, but home.nix still installs the
    # dotfiles on standalone Home Manager when the display matches.
    assertions = [
      {
        assertion = config.core.host.display == "wayland";
        message = "programs.wayland.waybar requires core.host.display = \"wayland\".";
      }
    ];

    home.packages = with pkgs; [
      blueman
      networkmanagerapplet
      pavucontrol
      swaynotificationcenter
    ];

    programs.waybar = {
      enable = true;
      systemd.enable = true;
    };

    xdg.configFile = {
      "waybar/config.jsonc".source = localLib.utils.mkDotfilesSource {
        inherit config vars;
        source = ./dotfiles/config.jsonc;
        mode = cfg.dotfiles.mode;
      };
      "waybar/style.css".source = localLib.utils.mkDotfilesSource {
        inherit config vars;
        source = ./dotfiles/style.css;
        mode = cfg.dotfiles.mode;
      };
      # Shared with pywal's waybar export so the last writer wins. The target is
      # mutable, while the symlink itself is stable across rebuilds.
      "waybar/colors-waybar.css".source = config.lib.file.mkOutOfStoreSymlink colorsPath;
    };

    home.activation = {
      writeWaybarPaletteColors = lib.mkIf config.theme.palette.enable colors.activation;
      writeWaybarFallbackColors = lib.mkIf (!config.theme.palette.enable) (
        lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] ''
          # Seed a fresh cache without replacing colors previously written by pywal.
          if [[ ! -e ${lib.escapeShellArg colorsPath} ]]; then
            ${localLib.utils.mkMutableFileActivation {
              source = "${./dotfiles/colors-waybar.css}";
              target = colorsPath;
            }}
          fi
        ''
      );
    };
  };
}
