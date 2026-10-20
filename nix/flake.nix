{
  description = "My very cool nixos system";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
        nixosConfigurations = {
          yrnNixDesktop = nixpkgs.lib.nixosSystem {
            inherit system;
            specialArgs = { inherit inputs; };
            modules = [
              inputs.stylix.nixosModules.stylix
              ./machines/desktop.nix
              home-manager.nixosModules.home-manager {
                home-manager.useGlobalPkgs = true;
                home-manager.backupFileExtension = "backup";
                home-manager.useUserPackages = true;

                home-manager.users.yrn = import ./home-manager/home.nix;

                # Optionally, use home-manager.extraSpecialArgs to pass arguments to home.nix
              }
            ];
          };
        };

        # dev tools that used to live in systemPackages
        # usage: nix develop ~/.dotfiles/nix
        devShells.${system}.default = pkgs.mkShell {
          packages = with pkgs; [
            clang
            libcxx
            libX11
            cmake
            nasm
            grub2
            libguestfs-with-appliance
            pipenv
          ];
        };

    };
}
