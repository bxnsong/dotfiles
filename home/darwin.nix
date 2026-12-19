{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ./omniwm ];

  # The desktoppr module sets the wallpaper but doesn't put the CLI on PATH.
  home.packages =
    lib.optional config.programs.desktoppr.enable config.programs.desktoppr.package
    ++ (with pkgs; [
      discord
      raycast
    ]);

  programs = {
    btop.enable = true;
    desktoppr = {
      enable = lib.mkDefault true;
      settings = {
        # Keep the store path stable when unrelated dotfiles change.
        picture = lib.mkDefault "${../data/wallpapers/1.jpg}";
        setOnlyOnce = lib.mkDefault true;
      };
    };
    ghostty.package = pkgs.ghostty-bin;
    jq.enable = true;
    pnpm.package = pkgs.pnpm.override { nodejs-slim = pkgs.nodejs-slim_26; };
  };
}
