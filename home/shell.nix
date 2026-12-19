{
  config,
  lib,
  luna,
  pkgs,
  ...
}:
let
  inherit (luna) colors;
  lunaSource = pkgs.fetchFromGitHub {
    owner = "WTFox";
    repo = "luna.nvim";
    rev = "575b27d51cae6d5c07c769ed8754e51ea9ad8c85";
    hash = "sha256-HcMJnNcbVrmNfGw3/4tXVl1Q0l8ZDxJaN9ahBnJRGk4=";
  };

  # Keep upstream's Bat syntax rules and translate its palette in one pass.
  batTheme = pkgs.runCommandLocal "luna.tmTheme" { } ''
    ${pkgs.neovim-unwrapped}/bin/nvim -u NONE -i NONE -l - <<'LUA'
    vim.opt.runtimepath:prepend("${lunaSource}")
    local upstream = require("luna.palette")
    local colors = ${lib.generators.toLua { } colors}
    local replacements = { [upstream.cursor_line.bg] = colors.cursor_line.bg }
    for key, color in pairs(colors) do
      if type(color) == "string" then
        replacements[upstream[key]] = color
      end
    end
    local theme = vim.fn.readfile("${lunaSource}/extras/bat/luna.tmTheme", "b")
    for i, line in ipairs(theme) do
      theme[i] = line:gsub("#%x%x%x%x%x%x", replacements)
    end
    vim.fn.writefile(theme, vim.env.out, "b")
    LUA
  '';
in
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
      settings = lib.importTOML ./starship/starship.toml // {
        palette = "luna";
        palettes.luna = luna.ansi;
      };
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
        "bg+" = colors.bg_alt;
        inherit (colors) bg fg info;
        spinner = colors.grey_light;
        hl = colors.signal;
        header = colors.signal;
        pointer = colors.grey_light;
        marker = colors.hint;
        "fg+" = colors.silver;
        prompt = colors.func;
        "hl+" = colors.signal;
        border = colors.bg;
      };
    };

    bat = {
      enable = true;
      config = {
        theme = "luna";
      };
      themes = {
        luna.src = batTheme;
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
