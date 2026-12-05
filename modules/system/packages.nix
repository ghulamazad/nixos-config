{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Desktop shell and apps
    quickshell
    ghostty
    brave-origin
    firefox
    nautilus
    mpv
    btop

    # Utilities
    wireplumber
    brightnessctl
    libnotify
    wl-clipboard
    grim
    slurp
    jq
    xdg-utils

    # Appearance
    papirus-icon-theme
    capitaine-cursors

    # Development (Rust)
    neovim
    git
    delta
    rustup
    gcc
    gdb
    ripgrep
    fd
    fzf
    tmux
    curl
  ];
}
