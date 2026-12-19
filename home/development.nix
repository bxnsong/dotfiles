{
  inputs,
  lib,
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

  };
}
