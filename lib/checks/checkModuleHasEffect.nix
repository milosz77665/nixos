{ lib, localLib, ... }:

# Returns leaf modules whose enabled configuration produces the same result as
# the disabled one, i.e. `enable = true` has no observable effect.
{
  basePath,
  roots,
  varsPath,
  droidVarsPath,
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
    kind: display: enable: module:
    moduleBase.buildConfiguration {
      inherit
        kind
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
    kind: display: enable: module:
    let
      configuration = buildConfiguration kind display enable module;
    in
    if kind == "home" then
      configuration.activationPackage.drvPath
    else
      configuration.config.system.build.toplevel.drvPath;

  # Nix-on-droid's activation package cannot be forced without its cache, so
  # compare the values of the options the droid file defines instead.
  droidHasEffect =
    display: module:
    let
      enabled = buildConfiguration "droid" display true module;
      disabled = buildConfiguration "droid" display false module;
      targetFile = toString (module.path + "/${targetFiles.droid}");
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
    kind: display: module:
    let
      result = builtins.tryEval (
        if kind == "droid" then
          droidHasEffect display module
        else
          targetDerivation kind display true module != targetDerivation kind display false module
      );
    in
    {
      evaluated = result.success;
      hasEffect = result.success && result.value;
    };

  # Stops at the first display that shows an effect, so a display-conditional
  # effect is not missed.
  checkDisplays =
    kind: module: displays:
    if displays == [ ] then
      {
        evaluated = false;
        hasEffect = false;
      }
    else
      let
        outcome = effectOnDisplay kind (builtins.head displays) module;
        rest = checkDisplays kind module (builtins.tail displays);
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
    kind: module:
    let
      outcome = checkDisplays kind module (candidateDisplays module);
    in
    lib.optional (outcome.evaluated && !outcome.hasEffect) (
      "${module.name} (${kind}): enable = true changes nothing"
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
