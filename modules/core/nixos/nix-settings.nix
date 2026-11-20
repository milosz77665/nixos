{ lib, ... }:
{
  nix.settings.experimental-features = lib.mkDefault [
    "nix-command"
    "flakes"
  ];

  # Not mkDefault on purpose: hosts that override nixpkgs.config must use
  # mkForce, so the global allowUnfree policy cannot be changed silently.
  nixpkgs.config.allowUnfree = true;

  nix.gc = lib.mkDefault {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
}
