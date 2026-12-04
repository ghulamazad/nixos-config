{ ... }:

{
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
