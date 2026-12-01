{ ... }:

{
  networking.networkmanager.enable = true;

  users.users.thesystemsdev.extraGroups = [
    "networkmanager"
  ];

  hardware.bluetooth.enable = true;
}