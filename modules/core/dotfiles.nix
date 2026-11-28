{ lib, ... }:
{
  options.core.dotfiles = {
    mode = lib.mkOption {
      type = lib.types.enum [
        "store"
        "live"
      ];
      default = "store";
      description = ''
        How Home Manager deploys static dotfiles. "store" uses the sources
        imported into the Nix store; "live" links to the local checkout at
        vars.repoPath so edits apply without another activation.
      '';
    };
  };
}
