{ lib, localLib, ... }:

# Returns problems for leaf modules that fail to evaluate to a real derivation
# on the project base for every target they provide an integration file for.
{
  basePath,
  roots,
  varsPath,
  droidVarsPath,
}:
let
  # Profiles compose other modules and are evaluated by the profile check.
  modules = builtins.filter (module: builtins.head module.relative != "profiles") (
    localLib.utils.getModuleDirectories { inherit basePath roots; }
  );

  droidVars = import droidVarsPath;

  targetFiles = {
    home = "home.nix";
    system = "system.nix";
    droid = "droid.nix";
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

  sanitize =
    value:
    if builtins.isAttrs value && (value.type or null) == "derivation" then
      "<package>"
    else if builtins.isAttrs value then
      builtins.mapAttrs (_: sanitize) value
    else if builtins.isList value then
      builtins.map sanitize value
    else
      value;

  # Nix-on-droid's activation package references fixed cross-compiled proot
  # paths, which are unavailable without the nix-on-droid cache. Force the
  # environment derivation and the config values the module's file defines
  # instead.
  forceDroidModule =
    module: configuration:
    let
      targetFile = toString (module.path + "/${targetFiles.droid}");
      definedPaths = builtins.filter (
        path:
        let
          option = lib.attrByPath path null configuration.options;
        in
        option != null
        && lib.any (definition: toString definition.file == targetFile) (
          option.definitionsWithLocations or [ ]
        )
      ) (localLib.utils.getOptionPaths configuration.options);

      definedValues = builtins.map (path: lib.attrByPath path null configuration.config) definedPaths;
    in
    builtins.deepSeq (sanitize definedValues) configuration.config.environment.path.drvPath;

  buildConfiguration =
    kind: display: module:
    let
      enableModule = lib.setAttrByPath (module.relative ++ [ "enable" ]) true;
      enableWithDisplay = enableModule // {
        core.host.display = display;
      };
      commonArgs = {
        hostName = "module-check";
        customModulesPath = enableWithDisplay;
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

  forceDerivation =
    kind: display: module:
    let
      configuration = buildConfiguration kind display module;
    in
    if kind == "home" then
      builtins.seq configuration.activationPackage.drvPath true
    else if kind == "system" then
      builtins.seq configuration.config.system.build.toplevel.drvPath true
    else
      forceDroidModule module configuration;

  checkTarget =
    kind: module:
    let
      evaluated = builtins.map (
        display: (builtins.tryEval (forceDerivation kind display module)).success
      ) (candidateDisplays module);
    in
    lib.optional (!(lib.any (success: success) evaluated)) (
      "${module.name} (${kind}): failed to evaluate on the project base"
    );

  checkModule =
    module:
    lib.concatMap (
      kind:
      lib.optionals (builtins.pathExists (module.path + "/${targetFiles.${kind}}")) (
        checkTarget kind module
      )
    ) (builtins.attrNames targetFiles);
in
lib.concatMap checkModule modules
