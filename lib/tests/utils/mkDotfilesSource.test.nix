{ lib, ... }:
let
  projectRoot = "/project root";
  source = "${projectRoot}/modules/editor/dotfiles";
  mkSource = import ../../utils/mkDotfilesSource.nix { inherit lib projectRoot; };
  config = {
    core.dotfiles.mode = "live";
    lib.file.mkOutOfStoreSymlink = target: { symlinkTarget = target; };
  };
  arguments = {
    inherit config source;
    vars.repoPath = "/home/test/Nix Config";
  };
  succeeds = overrides: (builtins.tryEval (mkSource (arguments // overrides))).success;
in
{
  "test utils.mkDotfilesSource: store override needs neither repoPath nor symlink support" = {
    expr = mkSource (
      arguments
      // {
        config.core.dotfiles.mode = "live";
        vars = { };
        mode = "store";
      }
    );
    expected = source;
  };

  "test utils.mkDotfilesSource: live defaults to the configured mode and preserves spaces" = {
    expr = mkSource arguments;
    expected.symlinkTarget = "/home/test/Nix Config/modules/editor/dotfiles";
  };

  "test utils.mkDotfilesSource: live requires repoPath" = {
    expr = succeeds { vars = { }; };
    expected = false;
  };

  "test utils.mkDotfilesSource: live rejects a relative repoPath" = {
    expr = succeeds { vars.repoPath = "relative/checkout"; };
    expected = false;
  };

  "test utils.mkDotfilesSource: live rejects outside paths including similar root prefixes" = {
    expr = map (path: succeeds { source = path; }) [
      "/elsewhere/dotfiles"
      "${projectRoot}-other/modules/editor/dotfiles"
    ];
    expected = [
      false
      false
    ];
  };
}
