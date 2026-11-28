{ lib }:
{ config, ... }:
let
  anyAttrs = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    default = { };
  };

  permissiveFreeformType = import ../permissiveFreeformType.nix { inherit lib; };
in
{
  config._module.freeformType = permissiveFreeformType;

  options = {
    lib.file.mkOutOfStoreSymlink = lib.mkOption {
      type = lib.types.raw;
      default = path: path;
    };

    home = lib.mkOption {
      type = lib.types.submodule {
        freeformType = lib.types.attrsOf lib.types.anything;
        options = {
          packages = lib.mkOption {
            type = lib.types.listOf lib.types.package;
            default = [ ];
          };
          homeDirectory = lib.mkOption {
            type = lib.types.str;
            default = "/home/${config.home.username}";
          };
          username = lib.mkOption {
            type = lib.types.str;
            default = "name";
          };
          stateVersion = lib.mkOption {
            type = lib.types.str;
            default = "25.11";
          };
          sessionVariables = lib.mkOption {
            type = lib.types.attrsOf lib.types.str;
            default = { };
          };
          file = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
      };
      default = { };
    };

    assertions = lib.mkOption {
      type = lib.types.listOf lib.types.anything;
      default = [ ];
    };

    core.host = {
      kind = lib.mkOption {
        type = lib.types.enum [
          "nixos"
          "home"
          "droid"
        ];
        default = "home";
      };
      display = lib.mkOption {
        type = lib.types.enum [
          "wayland"
          "x11"
          "none"
        ];
        default = "none";
      };
      isWayland = lib.mkOption {
        type = lib.types.bool;
        default = config.core.host.display == "wayland";
      };
    };

    services = anyAttrs;
    systemd.user.services = anyAttrs;
    xdg.cacheHome = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/.cache";
    };
    xdg.configHome = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/.config";
    };
    xdg.configFile = anyAttrs;
    xdg.mimeApps = anyAttrs;
    gtk = anyAttrs;
    dconf.settings = anyAttrs;
    fonts.fontconfig = anyAttrs;
    xresources.properties = anyAttrs;
    terminal = anyAttrs;
  };
}
