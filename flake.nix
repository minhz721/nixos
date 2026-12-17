{
  description = "NixOS configuration";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mitos = {
      url = "github:mitos-editor/mitos";
    };

    # nix-wrapper-modules = {
    #   url = "github:nix-community/nix-wrapper-modules";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sublime-fmt = {
      url = "github:mitranim/sublime-fmt";
      flake = false;
    };
    sublime-nix = {
      url = "github:wmertens/sublime-nix";
      flake = false;
    };
    sublime-dracula = {
      url = "github:dracula/sublime";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      user = "leomin";
      theme = import ./theme.nix;
    in
    {
      nixosConfigurations.${user} = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs user theme;
        };
        modules = [
          ./configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "bak";
              extraSpecialArgs = {
                inherit inputs user theme;
              };
              users.${user} = import ./home-manager/default.nix;
            };
          }
        ];
      };
    };
}
