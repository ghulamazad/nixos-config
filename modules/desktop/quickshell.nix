# Quickshell runs as a systemd user service inside the graphical session
# (UWSM starts graphical-session.target). It restarts if it crashes.
{ pkgs, ... }:

{
  systemd.user.services.quickshell = {
    description = "Quickshell";

    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];

    # User services get a nearly empty PATH. The launcher starts applications
    # from this service, so give it the system profile (adds .../sw/bin).
    path = [ "/run/current-system/sw" ];

    # Applications started from the launcher inherit this, so Brave uses Wayland.
    environment.NIXOS_OZONE_WL = "1";

    serviceConfig = {
      ExecStart = "${pkgs.quickshell}/bin/quickshell";
      Restart = "on-failure";
      RestartSec = 2;
    };
  };
}
