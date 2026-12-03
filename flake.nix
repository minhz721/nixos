{
  description = "NixOS configuration";
  inputs = {
    # Stable
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    # Unstable
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-wrapper-modules = {
      url = "github:nix-community/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mitos = {
      url = "github:mitos-editor/mitos";
    };

    sublime-lsp = {
      url = "github:sublimelsp/LSP";
      flake = false;
    };
    sublime-formatter = {
      url = "github:bitst0rm-pub/Formatter";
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
      # package unstable
      pkgsUnstable = import inputs.nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      nixosConfigurations.${user} = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit
            inputs
            pkgsUnstable
            user
            ;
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
                inherit
                  inputs
                  pkgsUnstable
                  user
                  ;
              };
              users.${user} = import ./home-manager/default.nix;
            };
          }
        ];
      };
    };
}
