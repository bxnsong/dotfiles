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
      default ? false,
      home ? { },
    }:
    let
      configuration = inputs.home-manager.lib.homeManagerConfiguration {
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
      };
    in
    {
      "${username}@${hostname}" = configuration;
    }
    // lib.optionalAttrs default { ${username} = configuration; };

  mkDarwin =
    hostname:
    {
      username,
      system ? "aarch64-darwin",
      darwin ? { },
      home ? { },
    }:
    inputs.nix-darwin.lib.darwinSystem {
      specialArgs = { inherit system username; };
      modules = [
        ../hosts/common/darwin.nix
        darwin
        inputs.home-manager.darwinModules.home-manager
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
              ../home/default.darwin.nix
            ];
          };
        }
        inputs.nix-homebrew.darwinModules.nix-homebrew
        {
          nix-homebrew = {
            enable = true;
            autoMigrate = true;
            user = username;
            taps = with inputs; {
              "homebrew/homebrew-core" = homebrew-core;
              "homebrew/homebrew-cask" = homebrew-cask;
            };
            mutableTaps = false;
          };
        }
      ];
    };
in
{
  darwinConfigurations = lib.mapAttrs mkDarwin (hosts ../hosts/darwin);
  homeConfigurations = lib.foldl' lib.attrsets.unionOfDisjoint { } (
    lib.mapAttrsToList mkLinux (hosts ../hosts/linux)
  );
}
