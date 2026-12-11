{
  description = "Nixos config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helix = {
      url = "github:helix-editor/helix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    claude-desktop-nix = {
      url = "github:tomsch/claude-desktop-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-stable,
      ...
    }@inputs:
    let
      # role selects modules/nixos/<role>.nix ("desktop" or "server")
      mkHost =
        { hostname, role }:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs hostname; };
          modules = [
            ./modules/nixos
            ./modules/nixos/${role}.nix
            ./hosts/${hostname}/configuration.nix
            inputs.home-manager.nixosModules.default
            ./overlays
          ];
        };
    in
    {
      nixosConfigurations = {
        # Laptop
        framework = mkHost {
          hostname = "framework";
          role = "desktop";
        };

        # Home server / remote builder
        # hermes (Server RGB) and zeus (Server KB): add back once
        # hosts/<name>/ has a real configuration + hardware-configuration.
        hera = mkHost {
          hostname = "hera";
          role = "server";
        };
      };

    };
}
