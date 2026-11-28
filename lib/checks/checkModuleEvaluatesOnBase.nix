{ lib, localLib, ... }:

# Returns problems for leaf modules that fail to evaluate to a real derivation
# on the project base for every explicit platform case that provides an
# integration file for the module.
{
  basePath,
  roots,
  varsPath,
  droidVarsPath,
  platforms,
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
  # instead. The Home Manager tree embedded in nix-on-droid is evaluated
  # through its activation package.
  forceDroidModule =
    platform: module: configuration:
    if (platform.layer or platform.target) == "droid-home" then
      configuration.config.home-manager.config.home.activationPackage.drvPath
    else
      let
        targetFile = toString (module.path + "/${targetFiles.${platform.target}}");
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
    platform: module: configuration:
    if platform.target == "home" then
      builtins.seq configuration.activationPackage.drvPath true
    else if platform.target == "system" then
      builtins.seq configuration.config.system.build.toplevel.drvPath true
    else
      forceDroidModule platform module configuration;

  failedAssertions =
    configuration: builtins.filter (assertion: !assertion.assertion) configuration.config.assertions;

  # Returns whether the display evaluated and, if so, its failed assertions.
  checkDisplay =
    platform: module: display:
    let
      configuration = moduleBase.buildConfiguration {
        kind = platform.target;
        inherit (platform) system;
        inherit
          display
          module
          varsPath
          droidVarsPath
          ;
        enable = true;
      };
      result = builtins.tryEval (
        builtins.seq (forceDerivation platform module configuration) (failedAssertions configuration)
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
    platform: module:
    let
      describe = "${module.name} (${platform.name})";
      outcomes = builtins.map (checkDisplay platform module) (candidateDisplays module);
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

  appliesTo =
    platform: module:
    (platform.modules == null || builtins.elem module.name platform.modules)
    && builtins.pathExists (module.path + "/${moduleBase.platformFile platform}");

  checkModule =
    module:
    lib.concatMap (
      platform: lib.optionals (appliesTo platform module) (checkTarget platform module)
    ) platforms;
in
lib.concatMap checkModule modules
