{ ... }:

{
  environment.sessionVariables = {
    XCURSOR_THEME = "capitaine-cursors";
    XCURSOR_SIZE = "24";
  };

  environment.etc."xdg/gtk-3.0/settings.ini".text = ''
    [Settings]
    gtk-application-prefer-dark-theme=true
    gtk-icon-theme-name=Papirus-Dark
    gtk-cursor-theme-name=capitaine-cursors
    gtk-cursor-theme-size=24
  '';

  environment.etc."xdg/gtk-4.0/settings.ini".text = ''
    [Settings]
    gtk-application-prefer-dark-theme=true
    gtk-icon-theme-name=Papirus-Dark
    gtk-cursor-theme-name=capitaine-cursors
    gtk-cursor-theme-size=24
    gtk-interface-color-scheme=dark
  '';
    programs.dconf = {
    enable = true;

    profiles.user.databases = [
      {
        settings = {
          "org/gnome/desktop/interface" = {
            icon-theme = "Papirus-Dark";
          };
        };
      }
    ];
  };
}
