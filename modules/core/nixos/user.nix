{ vars, ... }:
{
  users.users.${vars.user.name} = {
    isNormalUser = true;
    description = vars.user.fullName;
    # "wheel" grants sudo access.
    extraGroups = [
      "wheel"
    ];
  };
}
