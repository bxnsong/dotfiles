# Apply the locked configuration
[macos]
switch:
    sudo darwin-rebuild switch --flake . --no-update-lock-file

# Apply the locked configuration
[linux]
switch:
    home-manager switch --flake . --no-update-lock-file

# Check Nix formatting, lint, and evaluate both hosts without switching
check:
    fd --extension nix --exec-batch nixfmt --check
    statix check
    nix eval --no-update-lock-file --raw .#darwinConfigurations.seol.config.system.build.toplevel.drvPath > /dev/null
    nix eval --no-update-lock-file --raw .#homeConfigurations.ben.activationPackage.drvPath > /dev/null
    @echo "Checks passed for seol (macOS) and san (WSL)."

# Always check and apply the new lock, even in a combined "just check update".
_update-inputs: && check switch
    nix flake update

# Update inputs, check both hosts, switch, then upgrade Homebrew packages
[macos]
update: _update-inputs
    # Switching first activates the new nix-homebrew taps.
    brew upgrade

# Update inputs, check both hosts and switch
[linux]
update: _update-inputs

# Prune system generations older than 30 days and collect unused store paths
[macos]
clean:
    sudo nix profile wipe-history --profile /nix/var/nix/profiles/system --older-than 30d
    sudo nix store gc

# Prune Home Manager generations older than 30 days and collect unused store paths
[linux]
clean:
    home-manager expire-generations "30 days ago"
    nix store gc

# Initialize OS Setup
init:
    just _init-{{os()}}

_init-linux:
    # Linux init

_init-macos:
    # macOS init

_init-windows:
    # Windows init
