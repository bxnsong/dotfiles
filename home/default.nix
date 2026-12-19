{
  imports = [
    ./shell.nix
    ./terminal.nix
    ./git
    ./development.nix
  ];

  _module.args.luna = import ./luna.nix;

  home.stateVersion = "25.11";
  manual.manpages.enable = false;
  programs.home-manager.enable = true;
}
