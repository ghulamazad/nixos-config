{ ... }:

{
  imports = [
    ./hardware-configuration.nix

    ../../modules/system/boot.nix
    ../../modules/system/base.nix
    ../../modules/system/security.nix
    ../../modules/system/storage.nix
    ../../modules/system/memory.nix
    ../../modules/system/graphics.nix
    ../../modules/system/shell.nix
    ../../modules/system/power.nix
    ../../modules/system/packages.nix
    ../../modules/system/networking.nix
    ../../modules/system/audio.nix
    # ../../modules/system/secure-boot.nix
    # ../../modules/system/encryption.nix

    ../../modules/desktop/fonts.nix
    ../../modules/desktop/appearance.nix
    ../../modules/desktop/portals.nix
    ../../modules/desktop/polkit.nix
    ../../modules/desktop/hyprland.nix
    ../../modules/desktop/quickshell.nix
    ../../modules/desktop/login.nix
  ];
}
