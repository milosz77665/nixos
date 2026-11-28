{ vars, ... }:
{
  users.users.${vars.user.name} = {
    isNormalUser = true;
    description = vars.user.fullName;
    home = vars.homeDirectory;
    # "wheel" grants sudo access.
    extraGroups = [
      "wheel"
    ];
  };
}
