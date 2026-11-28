rec {
  user = {
    name = "nix-on-droid";
    fullName = "full name";
  };

  homeStateVersion = "26.05";
  systemStateVersion = "24.05";
  homeDirectory = "/data/data/com.termux.nix/files/home";
  repoPath = "${homeDirectory}/.config/nixos";

  git = {
    username = "user name";
    email = "user@email.com";
  };
}
