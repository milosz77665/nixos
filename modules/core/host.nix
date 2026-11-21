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

  config = {
    # Derived from the enabled desktop profile instead of being assigned by each
    # profile directly. Enabling both profiles would otherwise surface as an
    # obscure merge conflict on this option; the assertion below reports the
    # mistake with a clear message instead.
    core.host.display = lib.mkDefault (
      if config.profiles.wayland.enable then
        "wayland"
      else if config.profiles.x11.enable then
        "x11"
      else
        "none"
    );

    assertions = [
      {
        assertion = !(config.profiles.wayland.enable && config.profiles.x11.enable);
        message = "profiles.wayland and profiles.x11 are mutually exclusive; enable only one display environment.";
      }
    ];
  };
}
