{ lib, localLib, ... }:

# Returns problems for profiles that fail to evaluate to a real derivation, or
# whose assertions fail, on any build target.
{
  basePath,
  varsPath,
  droidVarsPath,
}:
let
  moduleBase = import ./moduleBase.nix { inherit lib localLib; };
  inherit (moduleBase) buildConfiguration;

  # `basePath` points at `modules/profiles`, so restore the `profiles` root in
  # the option path used to enable each profile.
  profiles = builtins.map (profile: profile // { relative = [ "profiles" ] ++ profile.relative; }) (
    localLib.utils.getModuleDirectories { inherit basePath; }
  );

  targets = [
    "home"
    "system"
    "droid"
  ];

  failedAssertions =
    configuration: builtins.filter (assertion: !assertion.assertion) configuration.config.assertions;

  # Nix-on-droid's activation package embeds fixed cross-compiled proot store
  # paths, which pure evaluation cannot reference. Force the environment
  # derivation and the Home Manager activation package instead.
  droidDerivation =
    configuration:
    builtins.seq configuration.config.environment.path.drvPath configuration.config.home-manager.config.home.activationPackage.drvPath;

  targetDerivation =
    target: configuration:
    if target == "home" then
      configuration.activationPackage.drvPath
    else if target == "system" then
      configuration.config.system.build.toplevel.drvPath
    else
      droidDerivation configuration;

  describe = profile: target: "${lib.concatStringsSep "." profile.relative} (${target})";

  checkTarget =
    profile: target:
    let
      configuration = buildConfiguration {
        inherit
          varsPath
          droidVarsPath
          ;
        kind = target;
        module = profile;
        enable = true;
      };
      result = builtins.tryEval (
        builtins.seq (targetDerivation target configuration) (failedAssertions configuration)
      );
    in
    if !result.success then
      [ "${describe profile target}: failed to evaluate" ]
    else
      builtins.map (
        assertion: "${describe profile target}: failed assertion: ${assertion.message}"
      ) result.value;

  checkProfile = profile: builtins.concatMap (checkTarget profile) targets;
in
builtins.concatMap checkProfile profiles
