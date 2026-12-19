{ inputs, ... }:
let
  inherit (inputs.nixpkgs) lib;
  optionalModule = path: lib.optional (builtins.pathExists path) path;
  homeModules = hostname: [ ../home ] ++ optionalModule ../home/${hostname}.nix;
in
{
  mkLinux =
    {
      hostname,
      username ? "ben",
      system ? "x86_64-linux",
    }:
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = import inputs.nixpkgs { inherit system; };
      extraSpecialArgs = { inherit inputs; };
      modules = homeModules hostname ++ [
        {
          home = {
            inherit username;
            homeDirectory = "/home/${username}";
          };
        }
      ];
    };

  mkDarwin =
    {
      hostname,
      username ? "ben",
      system ? "aarch64-darwin",
    }:
    inputs.nix-darwin.lib.darwinSystem {
      specialArgs = { inherit system inputs username; };
      modules = [
        ../hosts/common/darwin.nix
      ]
      ++ optionalModule ../hosts/darwin/${hostname}.nix
      ++ [
        inputs.home-manager.darwinModules.home-manager
        {
          networking.hostName = hostname;
          networking.computerName = hostname;
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "backup";
            extraSpecialArgs = { inherit inputs; };
            users.${username}.imports = homeModules hostname ++ [ ../home/default.darwin.nix ];
          };
        }
        inputs.nix-homebrew.darwinModules.nix-homebrew
        {
          nix-homebrew = {
            enable = true;
            # nix-homebrew derives this metadata from its own lock file.
            package = inputs.nix-homebrew.inputs.brew-src // {
              name = "brew-7.0.11";
              version = "7.0.11";
            };
            enableRosetta = true;
            autoMigrate = true;
            user = username;
            taps = with inputs; {
              "homebrew/homebrew-core" = homebrew-core;
              "homebrew/homebrew-cask" = homebrew-cask;
              "homebrew/homebrew-bundle" = homebrew-bundle;
            };
            mutableTaps = false;
          };
        }
      ];
    };
}
