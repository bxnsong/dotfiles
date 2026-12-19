{ config, pkgs, ... }:
let
  download-song = import ./scripts/download-song.nix {
    inherit pkgs;
    destination = "${config.home.homeDirectory}/OneDrive/Documents/Music/Samples/References";
  };
in
{
  home.packages = [
    download-song
    pkgs.orbstack
  ];

  # Docker discovers CLI plugins separately from executables on PATH.
  home.file = {
    ".docker/cli-plugins/docker-buildx".source = "${pkgs.orbstack}/bin/docker-buildx";
    ".docker/cli-plugins/docker-compose".source = "${pkgs.orbstack}/bin/docker-compose";
  };

  programs = {
    firefox = {
      enable = true;
      package = pkgs.firefox-bin;
    };
    go.enable = true;
  };
}
