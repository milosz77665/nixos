{ inputs, lib, ... }:
let
  localLib = {
    builders = {
      mkHome = import ./builders/mkHome.nix { inherit inputs localLib; };
      mkSystem = import ./builders/mkSystem.nix { inherit inputs localLib; };
      mkNixOnDroid = import ./builders/mkNixOnDroid.nix { inherit inputs localLib; };
    };
    importers = {
      mkImporter = import ./importers/mkImporter.nix;
      mkModulesImporter = import ./importers/mkModulesImporter.nix;
      mkRootImports = import ./importers/mkRootImports.nix { inherit localLib; };
    };
    utils = {
      getDirectories = import ./utils/getDirectories.nix { inherit lib; };
      getModuleDirectories = import ./utils/getModuleDirectories.nix { inherit lib; };
      getOptionPaths = import ./utils/getOptionPaths.nix { inherit lib; };
      getFiles = import ./utils/getFiles.nix { inherit lib; };
      getOrphanModuleFiles = import ./utils/getOrphanModuleFiles.nix { inherit lib; };
      checkVarsSchema = import ./utils/checkVarsSchema.nix { inherit lib; };
      varsSchemaPaths = import ./utils/varsSchemaPaths.nix;
      getUnknownVarsKeys = import ./utils/getUnknownVarsKeys.nix { inherit lib; };
      getDuplicatePackages = import ./utils/getDuplicatePackages.nix { inherit lib; };
      mkMutableFileActivation = import ./utils/mkMutableFileActivation.nix { inherit lib; };
      mkPaletteFile = import ./utils/mkPaletteFile.nix { inherit lib; };
    };
    checks = {
      checkModuleHasDefault = import ./checks/checkModuleHasDefault.nix;
      checkOptionHasDescription = import ./checks/checkOptionHasDescription.nix;
      checkOptionPathMatchesDirectory = import ./checks/checkOptionPathMatchesDirectory.nix;
      checkModuleIsolation = import ./checks/checkModuleIsolation.nix;
      checkModuleEvaluatesOnBase = import ./checks/checkModuleEvaluatesOnBase.nix;
      checkModuleHasEffect = import ./checks/checkModuleHasEffect.nix;
      checkHostEnablesActingModule = import ./checks/checkHostEnablesActingModule.nix;
      checkProfileEvaluates = import ./checks/checkProfileEvaluates.nix;
      checkNoOrphanModuleFiles = import ./checks/checkNoOrphanModuleFiles.nix;
      checkAllConfigurationsEvaluate = import ./checks/checkAllConfigurationsEvaluate.nix;
      checkVarsSchema = import ./checks/checkVarsSchema.nix;
      checkVarsUnknownKeys = import ./checks/checkVarsUnknownKeys.nix;
      mkFlakeChecks = import ./checks/mkFlakeChecks.nix;
      mkIsolationChecks = import ./checks/mkIsolationChecks.nix;
      mkStructureChecks = import ./checks/mkStructureChecks.nix;
      mkDuplicatePackageChecks = import ./checks/mkDuplicatePackageChecks.nix;
    };
    flake = {
      mkFormatter = import ./flake/mkFormatter.nix;
      mkHostIfVars = import ./flake/mkHostIfVars.nix { inherit lib; };
      moduleRoots = import ./flake/moduleRoots.nix;
      nixosHomePackages = import ./flake/nixosHomePackages.nix;
    };
  };
in
localLib
