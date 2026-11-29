{
  self,
  inputs,
  lib,
  localLib,
  testConfigurations,
}:
let
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
  roots = localLib.flake.moduleRoots.all;
  nixosHomePackages = localLib.flake.nixosHomePackages testConfigurations;

  # Explicit platform cases for the module checks. The fixture module sets
  # decide which modules are expected to work on Darwin and in the Droid
  # Home Manager, so Linux-only applications are not evaluated on every
  # target. Standalone Linux Home Manager keeps the full module set.
  moduleDirectories = builtins.filter (module: builtins.head module.relative != "profiles") (
    localLib.utils.getModuleDirectories {
      basePath = ../../modules;
      inherit roots;
    }
  );

  enabledModuleNames =
    configuration:
    builtins.map (module: module.name) (
      builtins.filter (
        module: lib.attrByPath (module.relative ++ [ "enable" ]) false configuration
      ) moduleDirectories
    );

  enabledModuleNamesForSystem =
    system: getConfig: configurations:
    lib.unique (
      lib.concatMap (configuration: enabledModuleNames (getConfig configuration)) (
        builtins.filter (configuration: configuration.pkgs.stdenv.hostPlatform.system == system) (
          builtins.attrValues configurations
        )
      )
    );

  modulePlatforms = [
    {
      name = "home/x86_64-linux";
      target = "home";
      system = "x86_64-linux";
      modules = null;
    }
    {
      name = "system/x86_64-linux";
      target = "system";
      system = "x86_64-linux";
      modules = null;
    }
    {
      name = "droid/aarch64-linux";
      target = "droid";
      system = "aarch64-linux";
      strategy = "values";
      modules = null;
    }
    {
      name = "home/aarch64-darwin";
      target = "home";
      system = "aarch64-darwin";
      modules = enabledModuleNamesForSystem "aarch64-darwin" (
        configuration: configuration.config
      ) testConfigurations.homeConfigurations;
    }
    {
      name = "droid-home/aarch64-linux";
      target = "droid";
      layer = "droid-home";
      system = "aarch64-linux";
      # The palette module intentionally does not write colors.json in the
      # nix-on-droid Home Manager tree; nix-on-droid does not consume it.
      modules = builtins.filter (name: name != "theme-palette") (
        enabledModuleNamesForSystem "aarch64-linux" (
          configuration: configuration.config.home-manager.config
        ) testConfigurations.nixOnDroidConfigurations
      );
    }
  ];

  modulesMissingDefault = localLib.checks.checkModuleHasDefault { inherit lib localLib; } {
    basePath = ../../modules;
    inherit roots;
  };

  optionDescriptionProblems = localLib.checks.checkOptionHasDescription { inherit lib localLib; } {
    basePath = ../../modules;
    inherit roots;
  };

  optionPathProblems = localLib.checks.checkOptionPathMatchesDirectory { inherit lib localLib; } {
    basePath = ../../modules;
    inherit roots;
  };

  orphanModuleFiles = localLib.checks.checkNoOrphanModuleFiles { inherit lib localLib; } {
    basePath = ../../modules;
    inherit roots;
  };

  moduleEvalProblems = localLib.checks.checkModuleEvaluatesOnBase { inherit lib localLib; } {
    basePath = ../../modules;
    inherit roots;
    varsPath = ../../hosts/test/vars.nix;
    droidVarsPath = ../../hosts/test/droid/vars.nix;
    platforms = modulePlatforms;
  };

  moduleEffectProblems = localLib.checks.checkModuleHasEffect { inherit lib localLib; } {
    basePath = ../../modules;
    inherit roots;
    varsPath = ../../hosts/test/vars.nix;
    droidVarsPath = ../../hosts/test/droid/vars.nix;
    platforms = modulePlatforms;
  };

  profileEvalProblems = localLib.checks.checkProfileEvaluates { inherit lib localLib; } {
    basePath = ../../modules/profiles;
    varsPath = ../../hosts/test/vars.nix;
    droidVarsPath = ../../hosts/test/droid/vars.nix;
  };

  allConfigurationProblems = localLib.checks.checkAllConfigurationsEvaluate { inherit lib; } {
    inherit (self)
      nixosConfigurations
      homeConfigurations
      nixOnDroidConfigurations
      ;
  };

  duplicatePackageProblems = localLib.checks.checkNoDuplicatePackages { inherit lib localLib; } {
    # System packages legitimately contain same-name packages (fuse/fuse3)
    # and split outputs (glibc tools), so only Home Manager packages are
    # comparable by name.
    hosts =
      lib.mapAttrs' (
        name: _: lib.nameValuePair "nixos/${name}" { home = nixosHomePackages name; }
      ) testConfigurations.nixosConfigurations
      // lib.mapAttrs' (
        name: configuration: lib.nameValuePair "home/${name}" { home = configuration.config.home.packages; }
      ) testConfigurations.homeConfigurations
      // lib.mapAttrs' (
        name: configuration:
        lib.nameValuePair "droid/${name}" {
          home = configuration.config.home-manager.config.home.packages;
        }
      ) testConfigurations.nixOnDroidConfigurations;
  };

  varsFiles = [
    # The shared fixture feeds the NixOS test hosts; the droid fixture feeds
    # the nix-on-droid test host.
    {
      path = "hosts/test/vars.nix";
      requireSystemStateVersion = true;
    }
    {
      path = "hosts/test/droid/vars.nix";
      requireSystemStateVersion = true;
    }
    # Standalone Home Manager hosts do not set systemStateVersion.
    {
      path = "hosts/test/home/vars.nix";
      requireSystemStateVersion = false;
    }
    {
      path = "hosts/test/mac/vars.nix";
      requireSystemStateVersion = false;
    }
    {
      path = "hosts/vars.example.nix";
      requireSystemStateVersion = false;
    }
  ];

  varsSchemaProblems = localLib.checks.checkVarsSchema { inherit lib localLib; } {
    basePath = ../..;
    files = varsFiles;
  };

  varsUnknownKeyWarnings = localLib.checks.checkVarsUnknownKeys { inherit lib localLib; } {
    basePath = ../..;
    paths = map (file: file.path) varsFiles;
  };

  moduleIsolationProblems =
    localLib.checks.checkModuleIsolation
      {
        inherit lib localLib pkgs;
        pkgsUnstable = inputs.nixpkgs-unstable.legacyPackages.x86_64-linux;
        pkgsQtile = inputs.nixpkgs-qtile.legacyPackages.x86_64-linux;
        vars = import ../../hosts/test/vars.nix;
      }
      {
        basePath = ../../modules;
        inherit roots;
      };

  hostEnablesActingModuleWarnings =
    localLib.checks.checkHostEnablesActingModule { inherit lib localLib; }
      {
        basePath = ../../modules;
        inherit roots;
        configurationsForKind = {
          nixos = self.nixosConfigurations;
          home = self.homeConfigurations;
          droid = self.nixOnDroidConfigurations;
        };
      };

  warningChecks = {
    host-enables-acting-module = hostEnablesActingModuleWarnings;
    vars-unknown-keys = varsUnknownKeyWarnings;
  };

  warningMessages = lib.concatLists (
    lib.mapAttrsToList (
      name: warnings: builtins.map (warning: "${name}: ${warning}") warnings
    ) warningChecks
  );

  problemLines = lib.concatMapStringsSep "\n" (problem: "  - ${problem}");

  # Turns a list of problems into a check that fails when it is non-empty.
  mkProblemCheck =
    name: problems:
    pkgs.writeText name (
      if problems == [ ] then "ok\n" else throw ("${name}:\n" + problemLines problems)
    );

  # Warnings do not fail a check; they are traced during evaluation and
  # recorded in the check output.
  mkWarningCheck =
    name: warnings:
    pkgs.writeText name (if warnings == [ ] then "ok\n" else "warnings:\n" + problemLines warnings);
in
lib.warnIf (warningMessages != [ ]) ("check warnings:\n" + problemLines warningMessages) {
  x86_64-linux = {
    module-has-default = mkProblemCheck "module-has-default" modulesMissingDefault;
    option-has-description = mkProblemCheck "option-has-description" optionDescriptionProblems;
    option-path-matches-directory = mkProblemCheck "option-path-matches-directory" optionPathProblems;
    module-isolation = mkProblemCheck "module-isolation" moduleIsolationProblems;
    no-orphan-module-files = mkProblemCheck "no-orphan-module-files" orphanModuleFiles;
    module-evaluates-on-base = mkProblemCheck "module-evaluates-on-base" moduleEvalProblems;
    module-has-effect = mkProblemCheck "module-has-effect" moduleEffectProblems;
    profile-evaluates = mkProblemCheck "profile-evaluates" profileEvalProblems;
    all-configurations-evaluate = mkProblemCheck "all-configurations-evaluate" allConfigurationProblems;
    no-duplicate-packages = mkProblemCheck "no-duplicate-packages" duplicatePackageProblems;
    vars-schema = mkProblemCheck "vars-schema" varsSchemaProblems;
  }
  // lib.mapAttrs mkWarningCheck warningChecks;
}
