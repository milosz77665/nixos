{ lib, localLib }:
let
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
    [ "systemStateVersion" ]
  ];

  validVars = rec {
    user = {
      name = "alice";
      fullName = "Alice Smith";
    };
    homeStateVersion = "25.11";
    homeDirectory = "/home/${user.name}";
    repoPath = "${homeDirectory}/.config/nixos";
    git = {
      username = "alice";
      email = "alice@example.com";
    };
  };
in
{
  "test utils.getUnknownVarsKeys: should accept known keys" = {
    expr = localLib.utils.getUnknownVarsKeys {
      vars = validVars;
      inherit knownPaths;
    };

    expected = [ ];
  };

  "test utils.getUnknownVarsKeys: should accept optional systemStateVersion" = {
    expr = localLib.utils.getUnknownVarsKeys {
      vars = validVars // {
        systemStateVersion = "25.11";
      };
      inherit knownPaths;
    };

    expected = [ ];
  };

  "test utils.getUnknownVarsKeys: should report unknown top-level keys" = {
    expr = localLib.utils.getUnknownVarsKeys {
      vars = validVars // {
        homeDirectry = "/home/alice";
      };
      inherit knownPaths;
    };

    expected = [ "homeDirectry" ];
  };

  "test utils.getUnknownVarsKeys: should report unknown nested keys" = {
    expr = localLib.utils.getUnknownVarsKeys {
      vars = validVars // {
        git = validVars.git // {
          usernme = "alice";
        };
      };
      inherit knownPaths;
    };

    expected = [ "git.usernme" ];
  };

  "test utils.getUnknownVarsKeys: should report an unknown subtree only once" = {
    expr = localLib.utils.getUnknownVarsKeys {
      vars = validVars // {
        extra = {
          nested = 1;
        };
      };
      inherit knownPaths;
    };

    expected = [ "extra" ];
  };
}
