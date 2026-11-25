{ lib, localLib, ... }:

# Returns warnings for modules that a host enables in its `modules.nix` while
# the importers for that host's kind load no integration file for the module,
# which makes `enable = true` a silent no-op.
{
  basePath,
  roots,
  configurationsForKind,
}:
let
  targetFiles = {
    system = "system.nix";
    home = "home.nix";
    droid = "droid.nix";
  };

  # Mirrors the trees built by the builders: NixOS has a system and a Home
  # Manager tree, nix-on-droid has a droid and a Home Manager tree, standalone
  # Home Manager has a single Home Manager tree. Each tree reads its roots from
  # `moduleRoots.byTarget.<target>`.
  importedLayers = {
    nixos = [
      {
        target = "system";
        roots = localLib.flake.moduleRoots.byTarget.system;
      }
      {
        target = "home";
        roots = localLib.flake.moduleRoots.byTarget.system;
      }
    ];
    home = [
      {
        target = "home";
        roots = localLib.flake.moduleRoots.byTarget.home;
      }
    ];
    droid = [
      {
        target = "droid";
        roots = localLib.flake.moduleRoots.byTarget.droid;
      }
      {
        target = "home";
        roots = localLib.flake.moduleRoots.byTarget.home;
      }
    ];
  };

  # Profiles compose modules and are covered by the profile check.
  modules = builtins.filter (module: builtins.head module.relative != "profiles") (
    localLib.utils.getModuleDirectories { inherit basePath roots; }
  );

  isHostModulesFile =
    file:
    let
      filePath = toString file;
    in
    lib.hasInfix "/hosts/" filePath && lib.hasSuffix "/modules.nix" filePath;

  enabledByHost =
    configuration: module:
    let
      enablePath = module.relative ++ [ "enable" ];
      option = lib.attrByPath enablePath null configuration.options;
    in
    option != null
    && lib.attrByPath enablePath false configuration.config
    && lib.any (definition: isHostModulesFile definition.file) (option.definitionsWithLocations or [ ]);

  # An enabled module acts when at least one importer for the host kind loads
  # one of its integration files.
  loadsIntegrationFile =
    kind: module:
    let
      root = builtins.head module.relative;
    in
    lib.any (
      layer:
      lib.elem root layer.roots && builtins.pathExists (module.path + "/${targetFiles.${layer.target}}")
    ) importedLayers.${kind};

  checkHost =
    kind: hostName: configuration:
    builtins.map
      (
        module:
        "${hostName} (${kind}): ${module.name} is enabled but the importers load no integration file for it"
      )
      (
        builtins.filter (
          module: enabledByHost configuration module && !(loadsIntegrationFile kind module)
        ) modules
      );

  checkKind =
    kind: configurations: lib.concatLists (lib.mapAttrsToList (checkHost kind) configurations);
in
lib.concatLists (lib.mapAttrsToList checkKind configurationsForKind)
