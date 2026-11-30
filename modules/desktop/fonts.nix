{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    nerd-fonts.iosevka
    noto-fonts
    noto-fonts-color-emoji
    nerd-fonts.victor-mono    
  ];

  fonts.fontconfig.defaultFonts = {
    monospace = [
      "Iosevka Nerd Font"
    ];
  };
}
