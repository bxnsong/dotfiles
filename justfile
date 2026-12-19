switch:
    just _switch-{{os()}}

_switch-linux:
    home-manager switch --flake .

_switch-macos:
    sudo darwin-rebuild switch --flake .

# Check Nix formatting, lint, and evaluate both hosts without switching
check:
    fd --extension nix --exec-batch nixfmt --check
    statix check
    nix eval --no-update-lock-file --raw .#darwinConfigurations.seol.config.system.build.toplevel.drvPath > /dev/null
    nix eval --no-update-lock-file --raw .#homeConfigurations.ben.activationPackage.drvPath > /dev/null
    @echo "Checks passed for seol (macOS) and san (WSL)."

# Initialize OS Setup
init:
    just _init-{{os()}}

_init-linux:
    # Linux init

_init-macos:
    # macOS init

_init-windows:
    # Windows init
