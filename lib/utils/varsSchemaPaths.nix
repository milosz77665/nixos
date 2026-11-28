# Paths of the keys accepted by the vars schema. `systemStateVersion` is
# optional for non-system hosts, so it is known but not required.
let
  requiredPaths = [
    [
      "user"
      "name"
    ]
    [
      "user"
      "fullName"
    ]
    [ "homeStateVersion" ]
    [ "homeDirectory" ]
    [ "repoPath" ]
    [
      "git"
      "username"
    ]
    [
      "git"
      "email"
    ]
  ];
in
{
  inherit requiredPaths;
  knownPaths = requiredPaths ++ [ [ "systemStateVersion" ] ];
}
