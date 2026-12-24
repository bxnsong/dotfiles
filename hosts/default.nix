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

  nixGc = {
    nix.gc = {
      automatic = true;
      options = "--delete-older-than 14d";
    };
  };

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
          nixGc
          home
          (
            { pkgs, ... }:
            {
              nixpkgs.config.allowUnfree = true;
              nix.gc.dates = "Sun 03:15";
              systemd.user.services.nix-gc.Service.ExecStartPost = "${pkgs.nix}/bin/nix-store --optimise";

              home = {
                inherit username;
                homeDirectory = "/home/${username}";
              };
            }
          )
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
        nixGc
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
