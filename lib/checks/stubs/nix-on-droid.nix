{ lib }:
{ config, ... }:
let
  anyAttrs = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    default = { };
  };
in
{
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
        default = "droid";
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

    terminal = anyAttrs;
    home-manager = anyAttrs;
  };
}
