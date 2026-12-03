{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    git
    neovim
    ghostty
    nautilus
    rustup
    quickshell
  ];
}
