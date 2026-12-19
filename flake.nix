{
  description = "Home Manager flake";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";
    # Newer casks use `zap :not_required`, which needs a newer Homebrew parser.
    nix-homebrew.inputs.brew-src.url = "github:Homebrew/brew/7.0.11";
    homebrew-core = {
      url = "github:Homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:Homebrew/homebrew-cask";
      flake = false;
    };
    homebrew-bundle = {
      url = "github:Homebrew/homebrew-bundle";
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
