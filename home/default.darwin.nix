{ pkgs, ... }:
{
  imports = [ ./omniwm ];

  home.packages = with pkgs; [
    # The desktoppr module sets the wallpaper but doesn't put the CLI on PATH.
    desktoppr
    discord
    raycast
  ];

  programs = {
    btop.enable = true;
    desktoppr = {
      enable = true;
      settings = {
        # Keep the store path stable when unrelated dotfiles change.
        picture = "${../data/wallpapers/1.jpg}";
        setOnlyOnce = true;
      };
    };
    ghostty.package = pkgs.ghostty-bin;
    jq.enable = true;
    pnpm.package = pkgs.pnpm.override { nodejs-slim = pkgs.nodejs-slim_26; };
  };
}
