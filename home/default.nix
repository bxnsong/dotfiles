{ pkgs, ... }:
{
  imports = [
    ./shell.nix
    ./terminal.nix
    ./git
    ./development.nix
    ./nvim
  ];

  _module.args.luna = import ./luna.nix { inherit pkgs; };

  home.stateVersion = "25.11";
  manual.manpages.enable = false;
  programs.home-manager.enable = true;
}
