self: hostName:
let
  # Duplicate-package checks assume a single Home Manager user per NixOS host.
  users = builtins.attrNames self.nixosConfigurations.${hostName}.config.home-manager.users;
in
if users == [ ] then
  throw "nixosHomePackages: host ${hostName} has no home-manager users."
else if builtins.length users != 1 then
  throw "nixosHomePackages: host ${hostName} has ${toString (builtins.length users)} home-manager users; expected exactly one."
else
  self.nixosConfigurations.${hostName}.config.home-manager.users.${builtins.head users}.home.packages
