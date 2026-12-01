{ pkgs, ... }:

{
  home.username = "thesystemsdev";
  home.homeDirectory = "/home/thesystemsdev";

  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
  services.hyprpolkitagent.enable = true;

  home.packages = with pkgs; [
    go
    python3
  ];

  home.sessionPath = [
    "$HOME/.cargo/bin"
  ];
}