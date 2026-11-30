{ ... }:

{
  imports = [
    ./hardware-configuration.nix

    ../../modules/system/base.nix
    ../../modules/system/packages.nix
    ../../modules/desktop/fonts.nix
  ];
}