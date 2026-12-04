{ pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
  };

  users.users.thesystemsdev.shell = pkgs.zsh;
}
