let
  all = [
    "programs"
    "hardware"
    "theme"
    "desktop"
    "profiles"
  ];

  # Home Manager trees only read `<target>.nix` from a module, so hardware
  # modules (which provide only `system.nix`) have nothing to contribute.
  homeRoots = [
    "programs"
    "theme"
    "desktop"
    "profiles"
  ];
in
{
  inherit all;
  byTarget = {
    system = all;
    home = homeRoots;
    droid = homeRoots;
  };
}
