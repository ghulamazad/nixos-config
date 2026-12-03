{ ... }:

{
  # Default-deny inbound network policy.
  networking.firewall.enable = true;

  # Restrict access to the Nix daemon.
  nix.settings = {
    allowed-users = [
      "root"
      "@wheel"
    ];

    trusted-users = [
      "root"
    ];
  };
}
