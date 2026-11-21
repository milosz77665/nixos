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
        default = "nixos";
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

    environment.systemPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
    };
    environment.etc = anyAttrs;

    services = anyAttrs;
    security = anyAttrs;
    boot = anyAttrs;
    networking = anyAttrs;
    virtualisation = anyAttrs;
    users = anyAttrs;
    nixpkgs = anyAttrs;
    system = anyAttrs;

    hardware.bluetooth = anyAttrs;
    hardware.graphics = anyAttrs;
  };

  config.system.stateVersion = "25.11";
}
