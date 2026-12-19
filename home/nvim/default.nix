{
  inputs,
  lib,
  luna,
  pkgs,
  ...
}:
{
  imports = [ inputs.nixvim.homeModules.nixvim ];

  programs.nixvim = {
    enable = true;
    nixpkgs.useGlobalPackages = true;
    defaultEditor = true;
    vimAlias = true;
    wrapRc = true;
    impureRtp = false;

    globals.mapleader = " ";
    keymaps = import ./keymaps.nix;
    clipboard.register = "unnamedplus";
    clipboard.providers.wl-copy.enable = pkgs.stdenv.hostPlatform.isLinux;

    opts = {
      number = true;
      relativenumber = true;
      cursorline = true;
      signcolumn = "yes";
      scrolloff = 4;
      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      ignorecase = true;
      smartcase = true;
      splitright = true;
      splitbelow = true;
      undofile = true;
      wrap = false;
    };

    extraPlugins = [
      (pkgs.vimUtils.buildVimPlugin {
        pname = "luna.nvim";
        version = luna.source.rev;
        src = luna.source;
      })
    ];
    colorscheme = "luna";
    extraConfigLuaPre = ''
      if vim.env.SSH_TTY then vim.g.clipboard = "osc52" end
      require("luna").setup({
        on_colors = function(c)
          for k, v in pairs(${lib.generators.toLua { } luna.colors}) do
            c[k] = v
          end
          c.number, c.visual, c.float_border = c.keyword, c.border, c.border
          c.cursor_line_nr.fg = c.silver
          for key in pairs(c.diag) do c.diag[key] = c[key] end
          c.git.add.fg, c.git.delete.fg, c.git.change.fg = c.ok, c.error, c.signal
        end,
      })
    '';
    highlightOverride = with luna.diff; {
      DiffAdd.bg = add;
      DiffChange.bg = change;
      DiffDelete.bg = delete;
      DiffText.bg = text;
      DiffviewAddAsDelete.bg = delete;
      DiffviewDiffDeleteDim.fg = dim;
    };

    lsp.servers = {
      basedpyright.enable = true;
      biome.enable = true;
      gopls.enable = true;
      jsonls.enable = true;
      lua_ls.enable = true;
      marksman.enable = true;
      nil_ls.enable = true;
      ruff.enable = true;
      rust_analyzer.enable = true;
      tailwindcss.enable = true;
      tsc.enable = true;
    };

    extraPackages = [ pkgs.stylua ];
    plugins = {
      lspconfig.enable = true;
      blink-cmp = {
        enable = true;
        settings = {
          keymap.preset = "enter";
          sources.providers.snippets.opts.search_paths = [ "${./snippets}" ];
        };
      };
      treesitter = {
        enable = true;
        highlight.enable = true;
        grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
          bash
          c
          css
          diff
          gitcommit
          gitignore
          go
          gomod
          html
          javascript
          json
          lua
          luadoc
          markdown
          markdown_inline
          nix
          python
          query
          regex
          rust
          toml
          tsx
          typescript
          vim
          vimdoc
          yaml
        ];
      };
      conform-nvim = {
        enable = true;
        settings = {
          format_on_save.timeout_ms = 1000;
          formatters_by_ft = {
            nix = [ "nixfmt" ];
            lua = [ "stylua" ];
            python = [ "ruff_format" ];
          };
        };
      };
      lint = {
        enable = true;
        lintersByFt.nix = [ "statix" ];
      };

      sidekick = {
        enable = true;
        settings = {
          nes.enabled = false;
          cli.win.keys = {
            stopinsert = false;
            win_p = false;
            prompt = [
              "<C-x>"
              "prompt"
            ];
          };
        };
      };
      snacks = {
        enable = true;
        settings.picker.enabled = true;
      };
      oil = {
        enable = true;
        settings.keymaps = {
          "<C-h>" = false;
          "<C-s>" = false;
          "<C-l>" = false;
          "<C-t>" = false;
          gs = "actions.select_vsplit";
          gh = "actions.select_split";
        };
      };
      web-devicons.enable = true;
      gitsigns.enable = true;
      diffview = {
        enable = true;
        settings.enhanced_diff_hl = true;
      };
      mini-surround = {
        enable = true;
        settings.mappings = {
          add = "ys";
          delete = "ds";
          replace = "cs";
          find = "";
          find_left = "";
          highlight = "";
          update_n_lines = "";
        };
      };
    };
  };
}
