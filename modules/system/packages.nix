{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    git
    tmux
    fzf
    neovim
    ghostty
    nautilus
    rustup
    quickshell
    brave-origin
    brave
    mpv
    grim
    slurp
    jq
    wl-clipboard
    libnotify
    bluez
    rfkill
    brightnessctl
    coreutils
    gnugrep
    polkit
    iputils
  ];
}
