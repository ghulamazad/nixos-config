{ ... }:

{
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  # Trash, mounting USB drives and network locations in Nautilus.
  services.gvfs.enable = true;
}
