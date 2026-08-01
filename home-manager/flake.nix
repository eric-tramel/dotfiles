{
  description = "Home Manager configuration of eric";

  inputs = {
    mac-app-util.url = "github:hraban/mac-app-util";
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    claude-code.url = "github:sadjow/claude-code-nix";
  };

  outputs = { nixpkgs, home-manager, mac-app-util, claude-code, ... }:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      homeConfigurations."eric" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;

        # Specify your home configuration modules here, for example,
        # the path to your home.nix.
        modules = [ 
          mac-app-util.homeManagerModules.default
          ./home.nix 
        ];

        # Pass through arguments to home.nix
        extraSpecialArgs = { inherit claude-code; };
      };
    };
}
