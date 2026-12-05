{ ... }:

{
  networking.networkmanager = {
    enable = true;
    dns = "systemd-resolved";
  };

  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNS = [
        "1.1.1.1#cloudflare-dns.com"
        "1.0.0.1#cloudflare-dns.com"
        "2606:4700:4700::1111#cloudflare-dns.com"
        "2606:4700:4700::1001#cloudflare-dns.com"
      ];
      DNSOverTLS = true;
      FallbackDNS = [ ];
      LLMNR = false;
      MulticastDNS = false;
    };
  };

  users.users.thesystemsdev.extraGroups = [
    "networkmanager"
  ];

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };
}
