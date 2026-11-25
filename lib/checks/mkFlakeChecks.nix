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
      host-testWayland = self.nixosConfigurations.testWayland.config.system.build.toplevel;
      host-testX11 = self.nixosConfigurations.testX11.config.system.build.toplevel;
      host-testHome = self.homeConfigurations.testHome.activationPackage;
      eval-testDroid = pkgs.writeText "eval-testDroid" (
        builtins.toJSON {
          theme = builtins.attrNames self.nixOnDroidConfigurations.testDroid.config.home-manager.config.theme;
          homeDirectory =
            self.nixOnDroidConfigurations.testDroid.config.home-manager.config.home.homeDirectory;
        }
      );
    }
    // lib.mapAttrs mkWarningCheck warningChecks;

  aarch64-darwin = {
    host-testMac = self.homeConfigurations.testMac.activationPackage;
  };
}
