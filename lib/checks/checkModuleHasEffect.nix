{ lib, localLib, ... }:

# Returns leaf modules whose enabled configuration produces the same result as
# the disabled one, i.e. `enable = true` has no observable effect, for each
# explicit platform case.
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

  # Profiles compose other modules; their composition is checked by the
  # profile check.
  modules = builtins.filter (module: builtins.head module.relative != "profiles") (
    localLib.utils.getModuleDirectories { inherit basePath roots; }
  );

  buildConfiguration =
    platform: display: enable: module:
    moduleBase.buildConfiguration {
      kind = platform.target;
      inherit (platform) system;
      inherit
        display
        enable
        module
        varsPath
        droidVarsPath
        ;
    };

  # Evaluating the whole config forces unrelated upstream defaults, some of
  # which throw. The built derivation is the observable effect of enabling a
  # module instead.
  targetDerivation =
    platform: display: enable: module:
    let
      configuration = buildConfiguration platform display enable module;
      layer = platform.layer or platform.target;
    in
    if layer == "droid-home" then
      configuration.config.home-manager.config.home.activationPackage.drvPath
    else if platform.target == "home" then
      configuration.activationPackage.drvPath
    else
      configuration.config.system.build.toplevel.drvPath;

  # Nix-on-droid's activation package cannot be forced without its cache, so
  # compare the values of the options the droid file defines instead.
  droidHasEffect =
    platform: display: module:
    let
      enabled = buildConfiguration platform display true module;
      disabled = buildConfiguration platform display false module;
      targetFile = toString (module.path + "/${targetFiles.${platform.target}}");
      definedPaths = builtins.filter (
        path:
        let
          option = lib.attrByPath path null enabled.options;
        in
        option != null
        && lib.any (definition: toString definition.file == targetFile) (
          option.definitionsWithLocations or [ ]
        )
      ) (localLib.utils.getOptionPaths enabled.options);
      valuesJson =
        configuration:
        builtins.toJSON (
          sanitize (builtins.map (path: lib.attrByPath path null configuration.config) definedPaths)
        );
    in
    valuesJson enabled != valuesJson disabled;

  effectOnDisplay =
    platform: display: module:
    let
      result = builtins.tryEval (
        if (platform.strategy or "derivation") == "values" then
          droidHasEffect platform display module
        else
          targetDerivation platform display true module != targetDerivation platform display false module
      );
    in
    {
      evaluated = result.success;
      hasEffect = result.success && result.value;
    };

  # Stops at the first display that shows an effect, so a display-conditional
  # effect is not missed.
  checkDisplays =
    platform: module: displays:
    if displays == [ ] then
      {
        evaluated = false;
        hasEffect = false;
      }
    else
      let
        outcome = effectOnDisplay platform (builtins.head displays) module;
        rest = checkDisplays platform module (builtins.tail displays);
      in
      if outcome.evaluated && outcome.hasEffect then
        {
          evaluated = true;
          hasEffect = true;
        }
      else
        {
          evaluated = outcome.evaluated || rest.evaluated;
          hasEffect = rest.hasEffect;
        };

  # Evaluation failures are reported by checkModuleEvaluatesOnBase.
  checkTarget =
    platform: module:
    let
      outcome = checkDisplays platform module (candidateDisplays module);
    in
    lib.optional (outcome.evaluated && !outcome.hasEffect) (
      "${module.name} (${platform.name}): enable = true changes nothing"
    );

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
