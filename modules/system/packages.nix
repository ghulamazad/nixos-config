{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Development
    git
    neovim
    zed-editor
    rustup
    go
    python3

    # Terminal
    ghostty
    tmux
    fzf

    # Desktop
    quickshell
    nautilus
    brave-origin
    firefox

    # Multimedia
    mpv

    # Wayland utilities
    grim
    slurp
    wl-clipboard
    libnotify
    brightnessctl

    # Appearance
    papirus-icon-theme
    capitaine-cursors

    # Utils
    jq
    ripgrep
    btop
    feh
    ffmpeg
  ];
}
