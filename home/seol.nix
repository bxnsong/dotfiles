{ config, pkgs, ... }:
let
  download-song = import ./scripts/download-song.nix {
    inherit pkgs;
    destination = "${config.home.homeDirectory}/OneDrive/Documents/Music/Samples/References";
  };
in
{
  home.packages = [ download-song ];

  programs.go.enable = true;
}
