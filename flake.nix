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
      inherit (inputs.nixpkgs) lib;
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      bootstrap =
        system:
        let
          pkgs = inputs.nixpkgs.legacyPackages.${system};
          inherit (import ./home/luna.nix { inherit pkgs; }) colors;
        in
        pkgs.writeShellApplication {
          name = "bootstrap";
          runtimeInputs = [ pkgs.gum ];
          runtimeEnv = {
            BOOTSTRAP_SYSTEM = system;
            LUNA_ACCENT = colors.func;
            LUNA_BG = colors.bg;
            LUNA_FG = colors.fg;
            LUNA_MUTED = colors.grey_light;
            LUNA_OK = colors.ok;
            LUNA_ERROR = colors.error;
          };
          text = builtins.readFile ./bootstrap.sh;
        };
    in
    import ./hosts { inherit inputs; }
    // {
      apps = lib.genAttrs systems (system: {
        bootstrap = {
          type = "app";
          program = lib.getExe (bootstrap system);
        };
      });
    };
}
