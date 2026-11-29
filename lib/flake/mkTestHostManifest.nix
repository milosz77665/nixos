{ lib, configurations }:
let
  runners = {
    x86_64-linux = "ubuntu-latest";
    aarch64-linux = "ubuntu-24.04-arm";
    aarch64-darwin = "macos-26";
    x86_64-darwin = "macos-15-intel";
  };

  mkBuild =
    kind: prefix: suffix: host: configuration:
    let
      system = configuration.pkgs.stdenv.hostPlatform.system;
    in
    {
      inherit kind host;
      runner = runners.${system} or (throw "No CI runner configured for ${system}.");
      installable = "${prefix}.${host}.${suffix}";
    };
in
{
  configurations = lib.mapAttrs (_: builtins.attrNames) configurations;

  # Droid keeps its existing evaluation-only coverage.
  builds.include =
    lib.mapAttrsToList (mkBuild "NixOS" "nixosConfigurations"
      "config.system.build.toplevel"
    ) configurations.nixosConfigurations
    ++ lib.mapAttrsToList (mkBuild "Home Manager" "homeConfigurations"
      "activationPackage"
    ) configurations.homeConfigurations;
}
