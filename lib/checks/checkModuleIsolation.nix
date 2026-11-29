{
  lib,
  localLib,
  pkgs,
  pkgsUnstable,
  pkgsQtile,
  vars,
}:

# Returns problems for leaf modules whose files define project options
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

  moduleDefinitions =
    evaluated: module: optionPath:
    let
      option = lib.attrByPath optionPath null evaluated.options;
    in
    if option == null then
      [ ]
    else
      builtins.filter (definition: lib.hasPrefix "${toString module.path}/" (toString definition.file)) (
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
      kind = if file == null then "home" else lib.removeSuffix ".nix" file;
      evaluated = lib.evalModules {
        modules = [
          stubs.${kind}
          ../../modules/core/dotfiles.nix
        ]
        ++ moduleDefaults
        ++ [
          (lib.setAttrByPath (module.relative ++ [ "enable" ]) true)
          { core.host.display = displayFor module; }
        ]
        ++ lib.optional (file != null) (module.path + "/${file}");
        specialArgs = {
          inherit
            pkgs
            pkgsUnstable
            pkgsQtile
            vars
            localLib
            ;
          hostName = "test";
        };
      };

      outsideOptionPaths = builtins.filter (
        optionPath: !(isInside module.relative optionPath)
      ) declaredOptionPaths;

      describe =
        optionPath: definition:
        let
          source = lib.removePrefix "${toString module.path}/" (toString definition.file);
        in
        "${module.name}: ${source} sets ${pathToString optionPath} outside ${pathToString module.relative}";
    in
    lib.concatMap (
      optionPath: builtins.map (describe optionPath) (moduleDefinitions evaluated module optionPath)
    ) outsideOptionPaths;

  checkModule =
    module:
    let
      files = lib.filter (file: builtins.pathExists (module.path + "/${file}")) targetFiles;
    in
    # Defaults-only modules still need an evaluation context.
    lib.unique (lib.concatMap (checkFile module) (if files == [ ] then [ null ] else files));
in
lib.concatMap checkModule modules
