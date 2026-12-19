{
  description = "Home Manager flake";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";
    homebrew-core = {
      url = "github:Homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:Homebrew/homebrew-cask";
      flake = false;
    };
    codex-cli-nix.url = "github:sadjow/codex-cli-nix";
  };
  outputs =
    inputs:
    let
      inherit (import ./lib { inherit inputs; }) mkLinux mkDarwin;
    in
    {
      homeConfigurations = {
        ben = mkLinux {
          hostname = "san";
          username = "ben";
        };
      };
      darwinConfigurations = {
        seol = mkDarwin {
          hostname = "seol";
          username = "ben";
        };
      };
    };
}
