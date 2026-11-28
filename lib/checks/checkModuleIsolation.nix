{
  lib,
  localLib,
  pkgs,
  pkgsUnstable,
  vars,
}:

# Returns problems for leaf modules whose target files define project options
# outside the module's own option subtree.
{ basePath, roots }:
let
  targetFiles = [
    "home.nix"
    "system.nix"
    "droid.nix"
  ];

  # Composite modules (e.g. profiles) define options declared elsewhere, so
  # unknown definitions must not abort the check.
  permissiveFreeformType = import ./permissiveFreeformType.nix { inherit lib; };

  stubs = {
    home = import ./stubs/home-manager.nix { inherit lib; };
    system = import ./stubs/nixos.nix { inherit lib; };
    droid = import ./stubs/nix-on-droid.nix { inherit lib; };
  };

  # Profiles compose other modules, so the isolation rule does not apply to
  # them.
  modules = builtins.filter (module: builtins.head module.relative != "profiles") (
    localLib.utils.getModuleDirectories { inherit basePath roots; }
  );

  moduleDefaults = builtins.map (module: module.path + "/default.nix") modules;

  # Project options are the declared options; upstream namespaces such as
  # home-manager `programs.git` are not part of this list.
  declaredOptionPaths =
    localLib.utils.getOptionPaths
      (lib.evalModules {
        modules = [
          { config._module.freeformType = permissiveFreeformType; }
        ]
        ++ moduleDefaults;
      }).options;

  pathToString = path: lib.concatStringsSep "." path;

  isInside = prefix: path: lib.take (builtins.length prefix) path == prefix;

  fileHasDefinition =
    evaluated: file: optionPath:
    let
      option = lib.attrByPath optionPath null evaluated.options;
    in
    option != null
    && lib.any (definition: toString definition.file == toString file) (
      option.definitionsWithLocations or [ ]
    );

  displayFor =
    module:
    if lib.hasInfix "x11" module.name then
      "x11"
    else if lib.hasInfix "wayland" module.name then
      "wayland"
    else
      "none";

  checkFile =
    module: file:
    let
      kind = lib.removeSuffix ".nix" file;
      path = module.path + "/${file}";
      evaluated = lib.evalModules {
        modules = [
          stubs.${kind}
          ../../modules/core/dotfiles.nix
        ]
        ++ moduleDefaults
        ++ [
          (lib.setAttrByPath (module.relative ++ [ "enable" ]) true)
          path
          { core.host.display = displayFor module; }
        ];
        specialArgs = {
          inherit
            pkgs
            pkgsUnstable
            vars
            localLib
            ;
          hostName = "test";
        };
      };

      outsideOptionPaths = builtins.filter (
        optionPath: !(isInside module.relative optionPath) && fileHasDefinition evaluated path optionPath
      ) declaredOptionPaths;

      describe =
        optionPath:
        "${module.name}: ${file} sets ${pathToString optionPath} outside ${pathToString module.relative}";
    in
    builtins.map describe outsideOptionPaths;

  checkModule =
    module:
    lib.concatMap (checkFile module) (
      lib.filter (file: builtins.pathExists (module.path + "/${file}")) targetFiles
    );
in
lib.concatMap checkModule modules
