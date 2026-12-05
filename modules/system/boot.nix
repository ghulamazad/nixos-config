{ ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.editor = false;
  boot.loader.systemd-boot.configurationLimit = 6;
  boot.loader.timeout = 2;

  boot.loader.systemd-boot.bootCounting = {
    enable = true;
    tries = 3;
  };
}
