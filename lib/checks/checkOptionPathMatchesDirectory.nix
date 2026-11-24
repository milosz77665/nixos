{ lib, localLib }:

# Returns problems for modules that declare options outside their directory
# path or lack a boolean `enable` option at that path.
{ basePath, roots }:
let
  modules = localLib.utils.getModuleDirectories { inherit basePath roots; };

  # Composite modules (e.g. profiles) define options declared elsewhere, so
  # unknown definitions must not abort the check.
  permissiveFreeformType = import ./permissiveFreeformType.nix { inherit lib; };

  pathToString = path: lib.concatStringsSep "." path;

  checkModule =
    module:
    let
      evaluated = lib.evalModules {
        modules = [
          { config._module.freeformType = permissiveFreeformType; }
          (module.path + "/default.nix")
        ];
      };

      declared = localLib.utils.getOptionPaths evaluated.options;
      enablePath = module.relative ++ [ "enable" ];
      enableOption = lib.attrByPath enablePath null evaluated.options;

      outsideOptions = builtins.filter (
        path: lib.take (builtins.length module.relative) path != module.relative
      ) declared;

      describeOutsideOption =
        path: "${module.name}: ${pathToString path} is outside ${pathToString module.relative}";

      describeEnableProblem =
        if enableOption == null then
          "${module.name}: missing ${pathToString enablePath}"
        else if enableOption.type.name != "bool" then
          "${module.name}: ${pathToString enablePath} is not a bool option"
        else
          null;
    in
    builtins.map describeOutsideOption outsideOptions
    ++ lib.optional (describeEnableProblem != null) describeEnableProblem;
in
lib.concatMap checkModule modules
