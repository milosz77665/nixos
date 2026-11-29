{ lib, ... }:
let
  modules = [
    {
      name = "programs-alpha";
      relative = [
        "programs"
        "alpha"
      ];
    }
    {
      name = "programs-beta";
      relative = [
        "programs"
        "beta"
      ];
    }
    {
      name = "theme-palette";
      relative = [
        "theme"
        "palette"
      ];
    }
  ];

  configuration = system: config: {
    pkgs.stdenv.hostPlatform.system = system;
    inherit config;
  };

  alpha.programs.alpha.enable = true;
  beta.programs.beta.enable = true;

  testConfigurations = {
    nixosConfigurations = { };
    homeConfigurations = {
      laptop = configuration "aarch64-darwin" alpha;
      desktop = configuration "aarch64-darwin" (lib.recursiveUpdate alpha beta);
      linux = configuration "x86_64-linux" (throw "Do not inspect another platform's module set");
    };
    nixOnDroidConfigurations = {
      phone = configuration "aarch64-linux" {
        home-manager.config = alpha // {
          theme.palette.enable = true;
        };
      };
      tablet = configuration "aarch64-linux" { home-manager.config = beta; };
      other = configuration "x86_64-linux" (throw "Do not inspect another platform's module set");
    };
  };

  checkPlatforms =
    _:
    { platforms, ... }:
    let
      find = name: lib.findFirst (platform: platform.name == name) null platforms;
      expected = [
        "programs-alpha"
        "programs-beta"
      ];
    in
    lib.optional ((find "home/aarch64-darwin").modules != expected) "wrong Darwin modules"
    ++ lib.optional (
      (find "droid-home/aarch64-linux").modules != expected
    ) "wrong Droid Home Manager modules"
    ++ lib.optional ((find "home/x86_64-linux").modules != null) "restricted Linux module coverage";

  noProblems = _: _: [ ];
  checkNames = [
    "checkModuleHasDefault"
    "checkOptionHasDescription"
    "checkOptionPathMatchesDirectory"
    "checkNoOrphanModuleFiles"
    "checkProfileEvaluates"
    "checkAllConfigurationsEvaluate"
    "checkNoDuplicatePackages"
    "checkVarsSchema"
    "checkVarsUnknownKeys"
    "checkModuleIsolation"
    "checkHostEnablesActingModule"
  ];

  checks = import ../../checks/mkFlakeChecks.nix {
    inherit lib testConfigurations;
    self = throw "Module platform selection must not depend on flake output names";
    inputs.nixpkgs.legacyPackages.x86_64-linux.writeText = _: text: text;
    localLib = {
      flake = {
        moduleRoots.all = [ ];
        nixosHomePackages = _: _: [ ];
      };
      utils.getModuleDirectories = _: modules;
      checks = lib.genAttrs checkNames (_: noProblems) // {
        checkModuleEvaluatesOnBase = checkPlatforms;
        checkModuleHasEffect = checkPlatforms;
      };
    };
  };
in
{
  "test checks.mkFlakeChecks: selects and combines fixtures by platform for evaluation" = {
    expr = checks.x86_64-linux.module-evaluates-on-base;
    expected = "ok\n";
  };

  "test checks.mkFlakeChecks: preserves fixture selection for module effect checks" = {
    expr = checks.x86_64-linux.module-has-effect;
    expected = "ok\n";
  };
}
