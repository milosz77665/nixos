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
    kind: module: configuration:
    if kind == "home" then
      builtins.seq configuration.activationPackage.drvPath true
    else if kind == "system" then
      builtins.seq configuration.config.system.build.toplevel.drvPath true
    else
      forceDroidModule module configuration;

  failedAssertions =
    configuration: builtins.filter (assertion: !assertion.assertion) configuration.config.assertions;

  # Returns whether the display evaluated and, if so, its failed assertions.
  checkDisplay =
    kind: module: display:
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
      result = builtins.tryEval (
        builtins.seq (forceDerivation kind module configuration) (failedAssertions configuration)
      );
    in
    if result.success then
      {
        evaluated = true;
        assertionFailures = result.value;
      }
    else
      {
        evaluated = false;
        assertionFailures = [ ];
      };

  checkTarget =
    kind: module:
    let
      describe = "${module.name} (${kind})";
      outcomes = builtins.map (checkDisplay kind module) (candidateDisplays module);
      succeeded = lib.any (outcome: outcome.evaluated && outcome.assertionFailures == [ ]) outcomes;
      failing = lib.findFirst (
        outcome: outcome.evaluated && outcome.assertionFailures != [ ]
      ) null outcomes;
    in
    if succeeded then
      [ ]
    else if failing != null then
      builtins.map (
        assertion: "${describe}: failed assertion: ${builtins.toString assertion.message}"
      ) failing.assertionFailures
    else
      [ "${describe}: failed to evaluate on the project base" ];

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
