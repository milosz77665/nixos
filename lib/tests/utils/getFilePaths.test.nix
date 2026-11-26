{ lib, localLib }:
let
  basePath = ../fixtures/getFilePaths;
in
{
  "test utils.getFilePaths: should list files recursively and skip ignored directories" = {
    expr = localLib.utils.getFilePaths {
      inherit basePath;
      roots = [ "basic" ];
      ignoredDirectories = [ "dotfiles" ];
    };

    expected = [
      [
        "basic"
        "nested"
        "nested.txt"
      ]
      [
        "basic"
        "root.txt"
      ]
    ];
  };

  "test utils.getFilePaths: should include files in non-ignored directories" = {
    expr = localLib.utils.getFilePaths {
      inherit basePath;
      roots = [ "basic" ];
    };

    expected = [
      [
        "basic"
        "nested"
        "dotfiles"
        "ignored.txt"
      ]
      [
        "basic"
        "nested"
        "nested.txt"
      ]
      [
        "basic"
        "root.txt"
      ]
    ];
  };

  "test utils.getFilePaths: should return an empty list for a nonexistent basePath" = {
    expr = localLib.utils.getFilePaths {
      basePath = ../fixtures/getFilePaths/does-not-exist;
    };

    expected = [ ];
  };

  "test utils.getFilePaths: should return an empty list for a nonexistent basePath with roots" = {
    expr = localLib.utils.getFilePaths {
      basePath = ../fixtures/getFilePaths/does-not-exist;
      roots = [ "basic" ];
    };

    expected = [ ];
  };

  "test utils.getFilePaths: should return an empty list for an empty roots list" = {
    expr = localLib.utils.getFilePaths {
      inherit basePath;
      roots = [ ];
    };

    expected = [ ];
  };
}
