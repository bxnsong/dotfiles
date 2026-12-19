{
  config,
  lib,
  luna,
  pkgs,
  ...
}:
let
  inherit (luna) colors;

  # Keep upstream's Bat syntax rules and translate its palette in one pass.
  batTheme = pkgs.runCommandLocal "luna.tmTheme" { } ''
    ${pkgs.neovim-unwrapped}/bin/nvim -u NONE -i NONE -l - <<'LUA'
    vim.opt.runtimepath:prepend("${luna.source}")
    local upstream = require("luna.palette")
    local colors = ${lib.generators.toLua { } colors}
    local replacements = { [upstream.cursor_line.bg] = colors.cursor_line.bg }
    for key, color in pairs(colors) do
      if type(color) == "string" then
        replacements[upstream[key]] = color
      end
    end
    local theme = vim.fn.readfile("${luna.source}/extras/bat/luna.tmTheme", "b")
    for i, line in ipairs(theme) do
      theme[i] = line:gsub("#%x%x%x%x%x%x", replacements)
    end
    vim.fn.writefile(theme, vim.env.out, "b")
    LUA
  '';
in
{
  home.packages = with pkgs; [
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
      settings = {
        palette = "luna";
        palettes.luna = luna.ansi;

        format = "$username$hostname$directory$git_branch$git_state$cmd_duration$line_break$python$character";

        directory.style = "blue";

        character = {
          success_symbol = "[❯](purple)";
          error_symbol = "[❯](red)";
          vimcmd_symbol = "[❮](green)";
        };

        git_branch = {
          format = "[$branch]($style)";
          style = "bright-black";
        };

        git_state = {
          format = "([$state( $progress_current/$progress_total)]($style)) ";
          style = "bright-black";
        };

        cmd_duration = {
          format = "[$duration]($style) ";
          style = "yellow";
        };

        python = {
          format = "[$virtualenv]($style) ";
          style = "bright-black";
        };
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
