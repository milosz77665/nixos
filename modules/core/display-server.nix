{ lib, config, ... }:
{
  options.core.display-server = lib.mkOption {
    type = lib.types.enum [
      "wayland"
      "x11"
      "none"
    ];
    default = "none";
    description = "Display server protocol used by host (Wayland, X11, or none)";
  };

  config = {
    # Derived from the enabled desktop profile instead of being assigned by each
    # profile directly. Enabling both profiles would otherwise surface as an
    # obscure merge conflict on this option; the assertion below reports the
    # mistake with a clear message instead.
    core.display-server = lib.mkDefault (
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

    # Config-derived, so it is injected here instead of via builder specialArgs:
    # this module is imported into both the system and home-manager trees, and
    # system specialArgs do not cross the home-manager submodule boundary.
    _module.args = {
      isWayland = config.core.display-server == "wayland";
    };
  };
}
