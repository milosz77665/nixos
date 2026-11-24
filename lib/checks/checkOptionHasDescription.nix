{ lib, localLib }:

# Returns problems for module options that have no non-empty description.
{ basePath, roots }:
let
  modules = localLib.utils.getModuleDirectories { inherit basePath roots; };

  # Composite modules (e.g. profiles) define options declared elsewhere, so
  # unknown definitions must not abort the check.
  permissiveFreeformType = import ./permissiveFreeformType.nix { inherit lib; };

  pathToString = path: lib.concatStringsSep "." path;

  isBlank = text: lib.trim text == "";

  hasDescription = description: builtins.isString description && !(isBlank description);

  # `mkEnableOption` wraps its argument as "Whether to enable <name>."; a blank
  # argument leaves a blank middle part.
  hasBlankEnableText =
    description:
    lib.hasPrefix "Whether to enable " description
    && lib.hasSuffix "." description
    && isBlank (lib.removeSuffix "." (lib.removePrefix "Whether to enable " description));

  checkModule =
    module:
    let
      evaluated = lib.evalModules {
        modules = [
          { config._module.freeformType = permissiveFreeformType; }
          (module.path + "/default.nix")
        ];
      };

      describeProblem =
        path:
        let
          option = lib.attrByPath path null evaluated.options;
          description = option.description or null;
        in
        if !hasDescription description then
          "${module.name}: ${pathToString path} has no description"
        else if hasBlankEnableText description then
          "${module.name}: ${pathToString path} has empty enable option text"
        else
          null;
    in
    lib.filter (problem: problem != null) (
      builtins.map describeProblem (localLib.utils.getOptionPaths evaluated.options)
    );
in
lib.concatMap checkModule modules
