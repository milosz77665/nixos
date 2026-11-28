# Paths of the keys accepted by the vars schema. Hosts require only the keys
# their builders and enabled modules consume; conditional keys stay known so
# typo warnings still cover them.
let
  commonRequiredPaths = [
    [
      "user"
      "name"
    ]
    [ "homeStateVersion" ]
    [ "homeDirectory" ]
  ];

  nixosRequiredPaths = commonRequiredPaths ++ [
    [
      "user"
      "fullName"
    ]
  ];

  gitRequiredPaths = [
    [
      "git"
      "username"
    ]
    [
      "git"
      "email"
    ]
  ];

  liveDotfilesRequiredPaths = [ [ "repoPath" ] ];

  knownPaths = [
    [
      "user"
      "name"
    ]
    [
      "user"
      "fullName"
    ]
    [ "homeStateVersion" ]
    [ "systemStateVersion" ]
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
  inherit
    commonRequiredPaths
    nixosRequiredPaths
    gitRequiredPaths
    liveDotfilesRequiredPaths
    knownPaths
    ;
}
