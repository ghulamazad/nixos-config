{ pkgs, ... }:

{
  systemd.user.services.quickshell = {
    description = "Quickshell";

    wantedBy = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];

    serviceConfig = {
      ExecStart = "${pkgs.quickshell}/bin/quickshell";
      Restart = "on-failure";
    };
  };
}
