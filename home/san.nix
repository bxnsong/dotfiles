{ pkgs, inputs, ... }:
{
  nixpkgs.config.allowUnfree = true;
  home.packages =
    with pkgs;
    [
      ffmpeg-full
      ngrok
      pnpm
      yt-dlp
    ]
    ++ [
      inputs.codex-cli-nix.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
}
