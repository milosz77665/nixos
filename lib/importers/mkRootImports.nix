{ localLib }:
{
  modulesPath,
  target,
  roots,
}:
map (
  root:
  localLib.importers.mkModulesImporter {
    inherit target;
    basePath = modulesPath + "/${root}";
  }
) roots
