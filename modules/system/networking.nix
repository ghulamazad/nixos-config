{ ... }:

{
  networking.networkmanager = {
    enable = true;
    dns = "none";
  };

  networking.nameservers = [
    "1.1.1.1"
    "1.0.0.1"
    "2606:4700:4700::1111"
    "2606:4700:4700::1001"
  ];

  users.users.thesystemsdev.extraGroups = [
    "networkmanager"
  ];

  hardware.bluetooth.enable = true;
}
