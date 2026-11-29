{
  lib,
  ...
}:
{
  # The option path must match the directory under modules/:
  # modules/programs/<category>/<program> -> programs.<category>.<program>
  options.programs.category.program = {
    enable = lib.mkEnableOption "the program and its target-specific integration";
  };
}
