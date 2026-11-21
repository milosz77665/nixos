{
  lib,
  config,
  ...
}:
{
  options.core.host = {
    kind = lib.mkOption {
      type = lib.types.enum [
        "nixos"
        "home"
        "droid"
      ];
      default = "home";
      description = "Build target that imported this configuration.";
    };

    display = lib.mkOption {
      type = lib.types.enum [
        "wayland"
        "x11"
        "none"
      ];
      default = "none";
      description = "Display server protocol used by the host (Wayland, X11, or none).";
    };

    isWayland = lib.mkOption {
      type = lib.types.bool;
      default = config.core.host.display == "wayland";
      description = "Whether the host uses Wayland. Derived from core.host.display.";
    };
  };
}
