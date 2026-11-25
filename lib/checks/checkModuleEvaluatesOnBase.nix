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
  moduleBase = import ./moduleBase.nix { inherit lib localLib; };
  inherit (moduleBase) targetFiles candidateDisplays sanitize;

  # Profiles compose other modules and are evaluated by the profile check.
  modules = builtins.filter (module: builtins.head module.relative != "profiles") (
    localLib.utils.getModuleDirectories { inherit basePath roots; }
  );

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

  forceDerivation =
    kind: display: module:
    let
      configuration = moduleBase.buildConfiguration {
        inherit
          kind
          display
          module
          varsPath
          droidVarsPath
          ;
        enable = true;
      };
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
