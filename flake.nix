{
  description = "NixOS workstation configuration for azad";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, lanzaboote, ... }: {
    nixosConfigurations.azad = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      modules = [
        lanzaboote.nixosModules.lanzaboote
        ./hosts/azad/configuration.nix
      ];
    };
  };
}
