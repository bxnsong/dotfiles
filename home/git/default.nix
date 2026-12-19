{ lib, luna, ... }:
let
  inherit (luna) colors;
in
{
  programs = {
    difftastic.enable = true;

    git = {
      enable = true;
      settings = {
        user = {
          name = lib.mkDefault "Ben Soh";
          email = lib.mkDefault "ben.xiao.soh@gmail.com";
        };
        # Also use Delta for commands outside the module's per-command pagers.
        core.pager = "delta";
        diff.colorMoved = "default";
        fetch.prune = true;
        merge.conflictstyle = "diff3";
        pull.rebase = true;
      };
      includes = [ { path = ./themes.gitconfig; } ];
      ignores = [
        ".neoconf.json"
        "*.swp"
        ".lazy.lua"
      ];
    };

    gh = {
      enable = true;
      settings = {
        git_protocol = "ssh";
        editor = "nvim";
      };
    };

    delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        navigate = true;
        light = false;
        features = "catppuccin-mocha";
      };
    };

    lazygit = {
      enable = true;
      settings = {
        git.diffRenderers = [
          {
            type = "extDiff";
            command = "difft --color=always --context={{diffContext}}";
          }
        ];
        gui = {
          nerdFontsVersion = "3";
          theme = {
            activeBorderColor = [
              colors.func
              "bold"
            ];
            inactiveBorderColor = [ colors.border ];
            optionsTextColor = [ colors.func ];
            selectedLineBgColor = [ colors.cursor_line.bg ];
            selectedRangeBgColor = [ colors.cursor_line.bg ];
            cherryPickedCommitBgColor = [ colors.type ];
            cherryPickedCommitFgColor = [ colors.func ];
            unstagedChangesColor = [ colors.error ];
            defaultFgColor = [ colors.fg ];
            searchingActiveBorderColor = [
              colors.warning
              "bold"
            ];
          };
        };
      };
    };
  };
}
