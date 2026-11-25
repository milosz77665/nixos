{ lib, ... }:

# Returns problems for every flake configuration that fails to evaluate to a
# derivation path or fails an assertion.
{
  nixosConfigurations,
  homeConfigurations,
  nixOnDroidConfigurations,
}:
let
  # Nix-on-droid's activation package embeds fixed cross-compiled proot store
  # paths, which pure evaluation cannot reference. Force its environment and
  # Home Manager activation package instead.
  derivationPath =
    kind: configuration:
    if kind == "nixos" then
      configuration.config.system.build.toplevel.drvPath
    else if kind == "home" then
      configuration.activationPackage.drvPath
    else
      builtins.seq configuration.config.environment.path.drvPath configuration.config.home-manager.config.home.activationPackage.drvPath;

  # NixOS exposes failed assertions as data, so the first message can be
  # reported. Home Manager and nix-on-droid throw while evaluating the
  # configuration itself, which `tryEval` turns into a generic failure.
  firstFailedAssertion =
    configuration:
    builtins.tryEval (
      let
        failures = builtins.filter (assertion: !assertion.assertion) configuration.config.assertions;
      in
      if failures == [ ] then null else builtins.toString (builtins.head failures).message
    );

  describe = kind: hostName: "${hostName} (${kind})";

  checkConfiguration =
    kind: hostName: configuration:
    let
      assertion = firstFailedAssertion configuration;
      derivation = builtins.tryEval (derivationPath kind configuration);
    in
    if !derivation.success then
      [
        (
          if assertion.success && assertion.value != null then
            "${describe kind hostName}: failed assertion: ${assertion.value}"
          else
            "${describe kind hostName}: failed to evaluate"
        )
      ]
    else if assertion.success && assertion.value != null then
      [ "${describe kind hostName}: failed assertion: ${assertion.value}" ]
    else
      [ ];

  checkKind =
    kind: configurations: lib.concatLists (lib.mapAttrsToList (checkConfiguration kind) configurations);
in
lib.concatLists [
  (checkKind "nixos" nixosConfigurations)
  (checkKind "home" homeConfigurations)
  (checkKind "droid" nixOnDroidConfigurations)
]
