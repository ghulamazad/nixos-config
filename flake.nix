{
  description = "NixOS workstation configuration for azad";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = { nixpkgs, ... }: {
    nixosConfigurations.azad = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      modules = [
        ./hosts/azad/configuration.nix
      ];
    };
  };
}
