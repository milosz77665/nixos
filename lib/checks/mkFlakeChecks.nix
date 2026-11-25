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

  # Turns a list of problems into a check that fails when it is non-empty.
  mkProblemCheck =
    name: problems:
    pkgs.writeText name (
      if problems == [ ] then
        "ok\n"
      else
        throw ("${name}:\n" + lib.concatMapStringsSep "\n" (problem: "  - ${problem}") problems)
    );
in
{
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
      hosts = {
        testWayland = {
          home = nixosHomePackages "testWayland";
          system = self.nixosConfigurations.testWayland.config.environment.systemPackages;
        };
        testX11 = {
          home = nixosHomePackages "testX11";
          system = self.nixosConfigurations.testX11.config.environment.systemPackages;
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
    };

  aarch64-darwin = {
    host-testMac = self.homeConfigurations.testMac.activationPackage;
  };
}
