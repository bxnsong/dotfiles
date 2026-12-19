{
  username = "ben";

  darwin.homebrew.casks = [
    "macpacker"
    "onedrive"
  ];

  home =
    { config, pkgs, ... }:
    {
      imports = [ ../../home/git/ben.nix ];

      home.packages = [
        (import ../../home/scripts/download-song.nix {
          inherit pkgs;
          destination = "${config.home.homeDirectory}/OneDrive/Documents/Music/Samples/References";
        })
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
    };
}
