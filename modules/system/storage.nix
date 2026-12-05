{ lib, ... }:

{
  fileSystems = lib.genAttrs [ "/" "/home" "/nix" ] (_: {
    options = [ "noatime" "compress=zstd:1" ];
  });

  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };

  services.smartd = {
    enable = true;
    autodetect = true;
  };
}
