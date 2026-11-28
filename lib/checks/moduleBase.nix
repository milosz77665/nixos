{ lib, localLib }:

# Shared evaluation helpers for module checks. `buildConfiguration` evaluates
# the project base with one module's enable flag set to `enable`.
rec {
  targetFiles = {
    home = "home.nix";
    system = "system.nix";
    droid = "droid.nix";
  };

  # Default system per target tree. Platform checks override it explicitly.
  defaultSystems = {
    home = "x86_64-linux";
    system = "x86_64-linux";
    droid = "aarch64-linux";
  };

  # Target file a platform case exercises. The Home Manager tree embedded in
  # nix-on-droid is built from the droid builder but uses `home.nix` modules.
  platformFile =
    platform:
    targetFiles.${
      if (platform.layer or platform.target) == "droid-home" then "home" else platform.target
    };

  # Try the display the module name implies first. Other modules may still
  # require a display server (e.g. a display manager), so any display is
  # accepted.
  candidateDisplays =
    module:
    if lib.hasInfix "x11" module.name then
      [ "x11" ]
    else if lib.hasInfix "wayland" module.name then
      [ "wayland" ]
    else
      [
        "none"
        "wayland"
        "x11"
      ];

  # Reduces config values to data that can be compared as JSON.
  sanitize =
    value:
    if builtins.isAttrs value && (value.type or null) == "derivation" then
      "<package>"
    else if builtins.isFunction value then
      "<function>"
    else if builtins.isPath value then
      toString value
    else if builtins.isAttrs value then
      builtins.mapAttrs (_: sanitize) value
    else if builtins.isList value then
      builtins.map sanitize value
    else
      value;

  buildConfiguration =
    {
      kind,
      system ? defaultSystems.${kind},
      display ? null,
      enable,
      module,
      varsPath,
      droidVarsPath,
    }:
    let
      droidVars = import droidVarsPath;
      commonArgs = {
        hostName = "module-check";
        inherit system;
        # A null display leaves the choice to the module, which profiles need
        # because they set `core.host.display` themselves.
        customModulesPath =
          (lib.setAttrByPath (module.relative ++ [ "enable" ]) enable)
          // lib.optionalAttrs (display != null) {
            core.host.display = display;
          };
      };
    in
    if kind == "home" then
      localLib.builders.mkHome (commonArgs // { customVarsPath = varsPath; })
    else if kind == "system" then
      localLib.builders.mkSystem (
        commonArgs
        // {
          customVarsPath = varsPath;
          # Minimal NixOS boilerplate required to force the toplevel derivation.
          customConfigurationPath = {
            fileSystems."/" = {
              device = "/dev/sda1";
              fsType = "ext4";
            };
            boot.loader.grub.devices = [ "/dev/sda" ];
          };
        }
      )
    else
      localLib.builders.mkNixOnDroid (
        commonArgs
        // {
          customVarsPath = droidVarsPath;
          customNixOnDroidPath = {
            system.stateVersion = droidVars.systemStateVersion;
            # Avoid nix-on-droid's import-from-derivation of the host uid/gid,
            # which fails when evaluating a foreign platform.
            user.gid = 1000;
            user.uid = 1000;
          };
        }
      );
}
