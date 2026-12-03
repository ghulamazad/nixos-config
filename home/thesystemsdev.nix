{ pkgs, ... }:

{
  home.username = "thesystemsdev";
  home.homeDirectory = "/home/thesystemsdev";

  home.stateVersion = "26.11";

  programs.home-manager.enable = true;

  # User-level polkit authentication agent.
  services.hyprpolkitagent.enable = true;

  # User development tools.
  home.packages = with pkgs; [
    go
    python3
  ];

  # Cargo-installed command-line tools.
  home.sessionPath = [
    "$HOME/.cargo/bin"
  ];

  # Declaratively deploy Hyprland Lua configuration.
  xdg.configFile."hypr" = {
    source = ./hyprland;
    recursive = true;
  };
}