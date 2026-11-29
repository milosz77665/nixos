{ lib, localLib }:
let
  basePrograms = ../fixtures/mkModulesImporter/programs;
  baseGrouped = ../fixtures/mkModulesImporter/grouped-programs;
  baseEmpty = ../fixtures/getDirectories/empty-folder;
  baseDeep = ../fixtures/mkModulesImporter/deep-programs;
  baseNestedModule = ../fixtures/getModuleDirectories/nested-module;
  baseDotfiles = ../fixtures/getModuleDirectories/with-dotfiles;
in
{
  "test importers.mkModulesImporter: should discover and resolve direct module subdirectories for a specified target" =
    {
      expr = localLib.importers.mkModulesImporter {
        target = "home";
        basePath = basePrograms;
      } { inherit lib localLib; };

      expected = {
        imports = [
          (basePrograms + "/git/default.nix")
          (basePrograms + "/git/home.nix")

          (basePrograms + "/tmux/default.nix")

          (basePrograms + "/zsh/default.nix")
          (basePrograms + "/zsh/home.nix")
        ];
      };
    };

  "test importers.mkModulesImporter: should exclusively import target-matching files and ignore files belonging to other environments" =
    {
      expr = localLib.importers.mkModulesImporter {
        target = "droid";
        basePath = basePrograms;
      } { inherit lib localLib; };

      expected = {
        imports = [
          (basePrograms + "/git/default.nix")

          (basePrograms + "/tmux/default.nix")
          (basePrograms + "/tmux/droid.nix")

          (basePrograms + "/zsh/default.nix")
        ];
      };
    };

  "test importers.mkModulesImporter: should seamlessly resolve categorized module directories across nested paths" =
    {
      expr = localLib.importers.mkModulesImporter {
        target = "home";
        basePath = baseGrouped;
      } { inherit lib localLib; };

      expected = {
        imports = [
          (baseGrouped + "/cli/git/default.nix")
          (baseGrouped + "/cli/git/home.nix")

          (baseGrouped + "/cli/tmux/default.nix")

          (baseGrouped + "/gui/alacritty/default.nix")
          (baseGrouped + "/gui/alacritty/home.nix")
        ];
      };
    };

  "test importers.mkModulesImporter: should return empty imports array for an empty basePath" = {
    expr = localLib.importers.mkModulesImporter {
      target = "home";
      basePath = baseEmpty;
    } { inherit lib localLib; };

    expected = {
      imports = [ ];
    };
  };

  "test importers.mkModulesImporter: should discover modules deeper than two levels" = {
    expr =
      (localLib.importers.mkModulesImporter {
        target = "home";
        basePath = baseDeep;
      } { inherit lib localLib; }).imports;
    expected = [
      (baseDeep + "/category/group/editor/default.nix")
      (baseDeep + "/category/group/editor/home.nix")
    ];
  };

  "test importers.mkModulesImporter: should stop at a module instead of importing nested modules" = {
    expr =
      (localLib.importers.mkModulesImporter {
        target = "home";
        basePath = baseNestedModule;
      } { inherit lib localLib; }).imports;
    expected = [ (baseNestedModule + "/parent/default.nix") ];
  };

  "test importers.mkModulesImporter: should not import modules from dotfiles" = {
    expr =
      (localLib.importers.mkModulesImporter {
        target = "home";
        basePath = baseDotfiles;
      } { inherit lib localLib; }).imports;
    expected = [ (baseDotfiles + "/widget/default.nix") ];
  };

  "test importers.mkModulesImporter: should return empty imports array for a nonexistent basePath" = {
    expr = localLib.importers.mkModulesImporter {
      target = "home";
      basePath = ../fixtures/mkModulesImporter/does-not-exist;
    } { inherit lib localLib; };

    expected = {
      imports = [ ];
    };
  };
}
