{ pkgs, ... }:

{
  programs.zsh.enable = true;

  users.users.thesystemsdev.shell = pkgs.zsh;
}