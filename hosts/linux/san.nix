{
  username = "ben";
  default = true;

  home =
    { pkgs, ... }:
    {
      imports = [ ../../home/git/ben.nix ];

      home.packages = with pkgs; [
        ffmpeg-full
        ngrok
      ];
    };
}
