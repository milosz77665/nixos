{ pkgs, ... }:
{
  home.packages = with pkgs; [
    tree
    wget
    curl
    vim
    openssh

    ripgrep
    fd
    bat
    tldr
    zoxide
    eza

    btop
    duf
    dust

    p7zip
    zip
    gzip
    unzip
    gnutar

    jq
    nixfmt
  ];
}
