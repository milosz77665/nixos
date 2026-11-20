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
    # Config-derived, so it is injected here instead of via builder specialArgs:
    # this module is imported into both the system and home-manager trees, and
    # system specialArgs do not cross the home-manager submodule boundary.
    _module.args = {
      isWayland = config.core.display-server == "wayland";
    };
  };
}
