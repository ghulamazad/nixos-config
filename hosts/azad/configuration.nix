{ ... }:

{
  imports = [
    # ./hardware-configuration.nix

    ../../modules/system/boot.nix
    ../../modules/system/base.nix
    ../../modules/system/packages.nix
    ../../modules/system/networking.nix
    ../../modules/system/audio.nix

    ../../modules/desktop/fonts.nix
    ../../modules/desktop/portals.nix
    ../../modules/desktop/polkit.nix

    ../../modules/desktop/hyprland.nix
    ../../modules/desktop/login.nix
  ];
}