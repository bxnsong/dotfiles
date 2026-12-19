{
  inputs,
  lib,
  luna,
  pkgs,
  ...
}:
{
  home.packages =
    with pkgs;
    [
      biome
      just
      nixfmt
      (if stdenv.hostPlatform.isDarwin then nodejs_26 else nodejs_22)
      rustup
      statix
      tree-sitter
    ]
    # Let macOS use Apple's compiler so linking finds the system SDK libraries.
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.gcc ];

  programs = {
    pnpm.enable = true;
    uv.enable = true;

    codex = {
      enable = true;
      package = inputs.codex-cli-nix.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };

    neovim = {
      enable = true;
      initLua = ''require("config.lazy")'';
      defaultEditor = true;
      vimAlias = true;
      withPython3 = true;
      withRuby = true;
    };
  };

  xdg.configFile = {
    nvim = {
      source = ./nvim/config;
      recursive = true;
    };
    "nvim/lua/config/luna.lua".text = "return ${
      lib.generators.toLua { } {
        inherit (luna) colors diff;
      }
    }";
  };
}
