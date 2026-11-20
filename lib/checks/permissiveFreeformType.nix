{ lib }:
# Freeform type for definitions without a matching option (e.g. flat
# `programs.brave`): they still land in the eval config, while `mkIf`
# conditions are deferred so they cannot recurse.
lib.mkOptionType {
  name = "permissiveFreeform";
  description = "definition without a matching option";
  check = _: true;
  merge =
    _loc: defs:
    let
      walk =
        value:
        if builtins.isAttrs value && (value._type or null) == "if" then
          let
            inner = walk value.content;
          in
          if builtins.isAttrs inner then
            builtins.mapAttrs (_: v: if value.condition then walk v else null) inner
          else if value.condition then
            inner
          else
            null
        else if builtins.isAttrs value && (value._type or null) == "merge" then
          builtins.foldl' lib.recursiveUpdate { } (map walk value.contents)
        else if builtins.isAttrs value && (value._type or null) == "override" then
          walk value.content
        else if builtins.isAttrs value then
          builtins.mapAttrs (_: walk) value
        else
          value;
    in
    builtins.foldl' lib.recursiveUpdate { } (map (def: walk def.value) defs);
}
