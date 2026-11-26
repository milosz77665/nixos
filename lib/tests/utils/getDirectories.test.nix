{ lib, localLib }:

{
  "test utils.getDirectories: should return directories and ignore all file types (regular, hidden, no extension)" =
    {
      expr = localLib.utils.getDirectories { path = ../fixtures/getDirectories/mixed-contents; };

      expected = [
        ".hidden-dir"
        "audio"
        "video"
      ];
    };

  "test utils.getDirectories: should return an empty list for an empty directory" = {
    expr = localLib.utils.getDirectories { path = ../fixtures/getDirectories/empty-folder; };

    expected = [ ];
  };

  "test utils.getDirectories: should return an empty list for a nonexistent path" = {
    expr = localLib.utils.getDirectories { path = ../fixtures/getDirectories/does-not-exist; };

    expected = [ ];
  };
}
