{ inputs }:
let
  inherit (inputs.nixpkgs) lib;
  hosts =
    dir:
    let
      files = lib.filterAttrs (file: type: type == "regular" && lib.hasSuffix ".nix" file) (
        builtins.readDir dir
      );
    in
    lib.mapAttrs' (
      file: _: lib.nameValuePair (lib.removeSuffix ".nix" file) (import (dir + "/${file}"))
    ) files;

  mkLinux =
    hostname:
    {
      username,
      system ? "x86_64-linux",
      home ? { },
    }:
    lib.nameValuePair "${username}@${hostname}" (
      inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = import inputs.nixpkgs { inherit system; };
        extraSpecialArgs = { inherit inputs; };
        modules = [
          ../home
          home
          {
            nixpkgs.config.allowUnfree = true;
            home = {
              inherit username;
              homeDirectory = "/home/${username}";
            };
          }
        ];
      }
    );

  mkDarwin =
    hostname:
    {
      username,
      system ? "aarch64-darwin",
      darwin ? { },
      home ? { },
    }:
    inputs.nix-darwin.lib.darwinSystem {
      specialArgs = { inherit inputs system username; };
      modules = [
        ../darwin
        darwin
        inputs.home-manager.darwinModules.home-manager
        inputs.nix-homebrew.darwinModules.nix-homebrew
        {
          networking.hostName = hostname;
          networking.computerName = hostname;
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "backup";
            extraSpecialArgs = { inherit inputs; };
            users.${username}.imports = [
              ../home
              home
              ../home/darwin.nix
            ];
          };
        }
      ];
    };
in
{
  darwinConfigurations = lib.mapAttrs mkDarwin (hosts ./darwin);
  homeConfigurations = lib.mapAttrs' mkLinux (hosts ./linux);
}
