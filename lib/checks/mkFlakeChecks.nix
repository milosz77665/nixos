{
  self,
  inputs,
  lib,
  localLib,
}:
let
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
  roots = localLib.flake.moduleRoots.all;
  nixosHomePackages = localLib.flake.nixosHomePackages self;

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
  };

  moduleEffectProblems = localLib.checks.checkModuleHasEffect { inherit lib localLib; } {
    basePath = ../../modules;
    inherit roots;
    varsPath = ../../hosts/test/vars.nix;
    droidVarsPath = ../../hosts/test/droid/vars.nix;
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
  x86_64-linux =
    localLib.checks.mkIsolationChecks {
      basePath = ../../modules;
      inherit roots pkgs;
    } { inherit lib localLib; }
    // localLib.checks.mkStructureChecks {
      basePath = ../../modules;
      inherit roots pkgs;
    } { inherit lib localLib; }
    // localLib.checks.mkDuplicatePackageChecks {
      inherit pkgs;
      # System packages legitimately contain same-name packages (fuse/fuse3)
      # and split outputs (glibc tools), so only Home Manager packages are
      # comparable by name.
      hosts = {
        testWayland = {
          home = nixosHomePackages "testWayland";
        };
        testX11 = {
          home = nixosHomePackages "testX11";
        };
        testHome = {
          home = self.homeConfigurations.testHome.config.home.packages;
        };
        testMac = {
          home = self.homeConfigurations.testMac.config.home.packages;
        };
        testDroid = {
          home = self.nixOnDroidConfigurations.testDroid.config.home-manager.config.home.packages;
        };
      };
    } { inherit lib localLib; }
    // {
      module-has-default = mkProblemCheck "module-has-default" modulesMissingDefault;
      option-has-description = mkProblemCheck "option-has-description" optionDescriptionProblems;
      option-path-matches-directory = mkProblemCheck "option-path-matches-directory" optionPathProblems;
      module-isolation = mkProblemCheck "module-isolation" moduleIsolationProblems;
      no-orphan-module-files = mkProblemCheck "no-orphan-module-files" orphanModuleFiles;
      module-evaluates-on-base = mkProblemCheck "module-evaluates-on-base" moduleEvalProblems;
      module-has-effect = mkProblemCheck "module-has-effect" moduleEffectProblems;
      profile-evaluates = mkProblemCheck "profile-evaluates" profileEvalProblems;
      all-configurations-evaluate = mkProblemCheck "all-configurations-evaluate" allConfigurationProblems;
      vars-schema = mkProblemCheck "vars-schema" varsSchemaProblems;
    }
    // lib.mapAttrs mkWarningCheck warningChecks;
}
