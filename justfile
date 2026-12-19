# Apply the locked configuration
[macos]
switch:
    sudo darwin-rebuild switch --flake . --no-update-lock-file

# Apply the locked configuration
[linux]
switch:
    home-manager switch --flake . --no-update-lock-file

# Create a host if needed and apply it using the flake's tools
bootstrap:
    #!/usr/bin/env bash
    set -euo pipefail

    user=$(id -un)
    system=$(nix eval --impure --raw --expr builtins.currentSystem)
    os=${system##*-}
    case "$os" in
        darwin) host=$(scutil --get LocalHostName) ;;
        linux) host=$(hostname -s) ;;
        *) echo "Unsupported system: $system" >&2; exit 1 ;;
    esac

    file="hosts/$os/$host.nix"
    if [[ ! -e "$file" ]]; then
        echo "Creating $file for $user. Git details will be staged with the file."
        read -r -p "Git commit name (optional): " name || name=
        read -r -p "GitHub commit email (optional): " email || email=

        # Let Nix escape quotes, backslashes and interpolation in user input.
        write_setting() {
            [[ -n "$2" ]] || return 0
            local quoted
            quoted=$(value="$2" nix eval --impure --expr 'builtins.getEnv "value"')
            printf '  %s = %s;\n' "$1" "$quoted"
        }

        {
            echo '{'
            write_setting username "$user"
            write_setting system "$system"
            if [[ "$os" == darwin ]]; then
                printf '\n  darwin.homebrew.casks = [ ];\n'
            fi
            if [[ -n "$name" || -n "$email" ]]; then
                echo
                write_setting home.programs.git.settings.user.name "$name"
                write_setting home.programs.git.settings.user.email "$email"
            fi
            echo '}'
        } > "$file"
        git add -- "$file"
    fi

    owner=$(nix eval --raw --file "$file" username)
    if [[ "$owner" != "$user" ]]; then
        echo "$file belongs to $owner, but you are signed in as $user." >&2
        exit 1
    fi

    if [[ "$os" == darwin ]]; then
        sudo nix run --inputs-from . nix-darwin#darwin-rebuild -- \
            switch --flake ".#$host" --no-update-lock-file
    else
        nix run --inputs-from . home-manager -- \
            switch --flake ".#$user@$host" --no-update-lock-file
    fi

# Check Nix formatting, lint, and evaluate every host without switching
check:
    fd --extension nix --exec-batch nixfmt --check
    statix check
    nix eval --no-update-lock-file --json .#darwinConfigurations --apply 'builtins.mapAttrs (_: host: host.config.system.build.toplevel.drvPath)' > /dev/null
    nix eval --no-update-lock-file --json .#homeConfigurations --apply 'builtins.mapAttrs (_: host: host.activationPackage.drvPath)' > /dev/null
    @echo "Checks passed for all hosts."

# Always check and apply the new lock, even in a combined "just check update".
_update-inputs: && check switch
    nix flake update

# Update inputs, check all hosts, switch, then upgrade Homebrew packages
[macos]
update: _update-inputs
    # Switching first activates the new nix-homebrew taps.
    brew upgrade

# Update inputs, check all hosts and switch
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
