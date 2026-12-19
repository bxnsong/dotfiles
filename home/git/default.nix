{ lib, ... }:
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
              "#75a1c7"
              "bold"
            ];
            inactiveBorderColor = [ "#404040" ];
            optionsTextColor = [ "#75a1c7" ];
            selectedLineBgColor = [ "#212121" ];
            selectedRangeBgColor = [ "#212121" ];
            cherryPickedCommitBgColor = [ "#c4a8d6" ];
            cherryPickedCommitFgColor = [ "#75a1c7" ];
            unstagedChangesColor = [ "#e08585" ];
            defaultFgColor = [ "#e4e4e8" ];
            searchingActiveBorderColor = [
              "#d9a35a"
              "bold"
            ];
          };
        };
      };
    };
  };
}
