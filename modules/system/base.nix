{ ... }:

{
  networking.hostName = "azad";

  time.timeZone = "Asia/Kolkata";

  users.users.thesystemsdev = {
    isNormalUser = true;
    description = "TheSystemsDev";
    extraGroups = [
      "wheel"
    ];
  };

  security.sudo.wheelNeedsPassword = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.stateVersion = "26.11";

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  nix.optimise.automatic = true;
}
