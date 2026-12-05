{ lib, pkgs, ... }:

{
  environment.systemPackages = [ pkgs.sbctl ];

  # lanzaboote replaces systemd-boot
  boot.loader.systemd-boot.enable = lib.mkForce false;

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
    configurationLimit = 6;
  };
}
