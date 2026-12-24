{
  username = "ben";

  darwin.homebrew = {
    onActivation.cleanup = "uninstall";
    casks = [
      "macpacker"
      "onedrive"
    ];
  };

  home =
    { pkgs, ... }:
    {
      imports = [ ../../home/git/ben.nix ];

      home.packages = [
        pkgs.dust
        pkgs.ncdu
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
          policies = {
            DisableAppUpdate = true;
          };
        };
        go.enable = true;
      };
    };
}
