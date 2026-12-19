{ pkgs, ... }:
{
  imports = [ ./omniwm.nix ];

  home.packages = with pkgs; [
    discord
    raycast
  ];

  programs = {
    btop.enable = true;
    ghostty.package = pkgs.ghostty-bin;
    jq.enable = true;
    pnpm.package = pkgs.pnpm.override { nodejs-slim = pkgs.nodejs-slim_26; };
  };
}
