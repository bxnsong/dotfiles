{
  config,
  lib,
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    chafa
    tldr
    unzip
  ];

  programs = {
    fastfetch.enable = true;
    fd.enable = true;
    ripgrep.enable = true;
    yt-dlp.enable = true;
    zoxide.enable = true;

    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      dotDir = "${config.xdg.configHome}/zsh";
      oh-my-zsh = {
        enable = true;
        plugins = [ "gitfast" ];
      };
      shellAliases = {
        v = "nvim";
        cat = "bat";
      };
      sessionVariables.GIT_EDITOR = config.home.sessionVariables.EDITOR;
      # Load local settings before Home Manager initializes Zoxide.
      initContent = lib.mkOrder 850 ''
        if [[ -f "$HOME/.zshrc.local" ]]; then
          source "$HOME/.zshrc.local"
        fi
      '';
    };

    starship = {
      enable = true;
      settings = lib.importTOML ./starship/starship.toml;
    };

    eza = {
      enable = true;
      icons = "always";
    };

    fzf = {
      enable = true;
      defaultCommand = "fd --type f --color=always --exclude .git";
      defaultOptions = [ "--multi" ];
      colors = {
        "bg+" = "#1c1c1c";
        bg = "#060606";
        spinner = "#a8a8a8";
        hl = "#c2916a";
        fg = "#e4e4e8";
        header = "#c2916a";
        info = "#8c9cb8";
        pointer = "#a8a8a8";
        marker = "#b09080";
        "fg+" = "#c7c7c7";
        prompt = "#75a1c7";
        "hl+" = "#c2916a";
        border = "#060606";
      };
    };

    bat = {
      enable = true;
      config = {
        theme = "luna";
      };
      themes = {
        luna = {
          src = pkgs.fetchFromGitHub {
            owner = "WTFox";
            repo = "luna.nvim";
            rev = "575b27d51cae6d5c07c769ed8754e51ea9ad8c85";
            hash = "sha256-HcMJnNcbVrmNfGw3/4tXVl1Q0l8ZDxJaN9ahBnJRGk4=";
          };
          file = "extras/bat/luna.tmTheme";
        };
        mocha = {
          src = pkgs.fetchFromGitHub {
            owner = "catppuccin";
            repo = "bat";
            rev = "ba4d16880d63e656acced2b7d4e034e4a93f74b1";
            sha256 = "6WVKQErGdaqb++oaXnY3i6/GuH2FhTgK0v4TN4Y0Wbw=";
          };
          file = "Catppuccin-mocha.tmTheme";
        };
      };
    };
  };
}
