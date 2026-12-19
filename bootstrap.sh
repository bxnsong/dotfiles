# Run with nix run .#bootstrap. writeShellApplication supplies Bash, Gum and Luna.
export GUM_INPUT_PROMPT_FOREGROUND="$LUNA_ACCENT" GUM_INPUT_CURSOR_FOREGROUND="$LUNA_ACCENT"
export GUM_INPUT_PLACEHOLDER_FOREGROUND="$LUNA_MUTED"
export GUM_CONFIRM_PROMPT_FOREGROUND="$LUNA_FG" GUM_CONFIRM_SELECTED_BACKGROUND="$LUNA_ACCENT"
export GUM_CONFIRM_SELECTED_FOREGROUND="$LUNA_BG" GUM_SPIN_SPINNER_FOREGROUND="$LUNA_ACCENT"

fail() {
    gum style --foreground "$LUNA_ERROR" "✗  $1" >&2
    exit 1
}

done_step() {
    gum style --foreground "$LUNA_OK" "✓  $1"
}

confirm_apply() {
    if ! gum confirm "$1" --affirmative Apply --negative Cancel; then
        echo "Cancelled. No changes made."
        exit 0
    fi
}

# Let Nix escape quotes, backslashes and interpolation in user input.
write_setting() {
    [[ -n "$2" ]] || return 0
    local quoted
    quoted=$(value="$2" nix eval --impure --expr 'builtins.getEnv "value"')
    printf '  %s = %s;\n' "$1" "$quoted"
}

[[ -t 0 && -t 1 ]] || fail "Run bootstrap in an interactive terminal."
user=$(id -un)
os=${BOOTSTRAP_SYSTEM##*-}
[[ -f flake.nix && -d hosts/$os ]] || fail "Run bootstrap from the dotfiles directory."
if [[ $os == darwin ]]; then
    host=$(scutil --get LocalHostName)
    target=$host
    drv="darwinConfigurations.\"$target\".config.system.build.toplevel.drvPath"
else
    host=$(hostname -s)
    target="$user@$host"
    drv="homeConfigurations.\"$target\".activationPackage.drvPath"
fi
file="hosts/$os/$host.nix"

gum style --border rounded --border-foreground "$LUNA_ACCENT" --padding "0 2" \
    "$(gum style --bold --foreground "$LUNA_ACCENT" '✦  dotfiles')" \
    "   $user@$host  ·  $BOOTSTRAP_SYSTEM"

if [[ -e $file ]]; then
    owner=$(nix eval --raw --file "$file" username)
    [[ $owner == "$user" ]] || fail "$file belongs to $owner. You’re signed in as $user."
    done_step "Using $file"
    confirm_apply "Apply configuration?"
else
    gum style --bold "New host  ·  $file"
    gum style --foreground "$LUNA_MUTED" "Git details are saved in this file. Press Enter to skip either field."
    name=$(gum input --prompt "  Name   › " --placeholder "Git commit name")
    email=$(gum input --prompt "  Email  › " --placeholder "GitHub commit email")
    [[ -z $name ]] || printf '  Name    %s\n' "$name"
    [[ -z $email ]] || printf '  Email   %s\n' "$email"
    confirm_apply "Create and stage $file, then apply?"

    set -o noclobber
    {
        echo '{'
        write_setting username "$user"
        write_setting system "$BOOTSTRAP_SYSTEM"
        if [[ $os == darwin ]]; then
            printf '\n  darwin.homebrew.casks = [ ];\n'
        fi
        if [[ -n $name || -n $email ]]; then
            echo
            write_setting home.programs.git.settings.user.name "$name"
            write_setting home.programs.git.settings.user.email "$email"
        fi
        echo '}'
    } > "$file"
    git add -- "$file"
    done_step "Created and staged $file"
fi

gum spin --show-error --title "Evaluating $target…" -- \
    nix eval --raw --no-update-lock-file ".#$drv"
done_step "Evaluated $target"
gum style --bold --foreground "$LUNA_ACCENT" "Applying configuration…"
if [[ $os == darwin ]]; then
    sudo nix run --inputs-from . nix-darwin#darwin-rebuild -- \
        switch --flake ".#$target" --no-update-lock-file
else
    nix run --inputs-from . home-manager -- \
        switch --flake ".#$target" --no-update-lock-file
fi

echo
done_step "Setup complete  ·  $target"
gum style --foreground "$LUNA_MUTED" --padding "0 3" \
    "just switch   Apply changes" \
    "just update   Update dependencies" \
    "just clean    Remove old generations"
echo "Reopen your terminal. See the README for optional GitHub SSH setup."
if [[ $os == darwin ]]; then
    echo "⌘Space now belongs to Raycast. Enable launch at login in Raycast."
    if gum confirm "Open Raycast now?"; then
        open "$HOME/Applications/Home Manager Apps/Raycast.app"
    fi
elif [[ -n ${WSL_DISTRO_NAME:-} && ${SHELL:-} != */zsh ]]; then
    echo "See the README to set Zsh as your WSL login shell."
fi
