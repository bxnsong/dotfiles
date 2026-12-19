# dotfiles

My Nix configuration for macOS, Linux and WSL2.

## Setup

Sign in as the user who will run these dotfiles. If Nix isn't installed, use the [official Nix installer](https://github.com/NixOS/nix-installer#nix-installer) with flakes enabled.

```sh
curl -sSfL https://channels.nixos.org/nix-latest/nix-installer | sh -s -- install --enable-flakes
```

Open a new terminal, clone the repo and apply the configuration.

```sh
git clone https://github.com/bxnsong/dotfiles.git
cd dotfiles
nix run --inputs-from . nixpkgs#just -- bootstrap
```

Bootstrap reuses the configuration for your machine. On a new machine, it asks for your Git commit name and email, then creates and stages a host file. Press Enter to skip either prompt.

Reopen your terminal when setup finishes.

## After installation

### Raycast on macOS

Setup disables Spotlight’s keyboard shortcuts and assigns ⌘Space to Raycast. Launch Raycast once from the terminal to finish setup.

```sh
open "$HOME/Applications/Home Manager Apps/Raycast.app"
```

Enable launch at login in Raycast. If ⌘Space still doesn’t work, run `just switch` from the repo and restart Raycast.

### GitHub SSH (optional)

To push changes over SSH, run these commands from the repo. The [GitHub CLI](https://cli.github.com/manual/gh_auth_login) will prompt you to upload an existing public key or create a new key.

```sh
gh auth login --hostname github.com --git-protocol ssh
git remote set-url origin git@github.com:bxnsong/dotfiles.git
```

### Zsh on WSL

If WSL still opens Bash, register Zsh in `/etc/shells` and set it as your login shell.

```sh
if zsh_path=$(command -v zsh); then
  grep -Fxq "$zsh_path" /etc/shells || echo "$zsh_path" | sudo tee -a /etc/shells
  chsh -s "$zsh_path"
fi
```

Close and reopen WSL to start Zsh.

## Example host

On an Apple Silicon Mac named `nova`, you could edit `hosts/darwin/nova.nix` to install Notion and increase Ghostty’s font size.

```nix
{
  username = "alex";
  system = "aarch64-darwin";

  darwin.homebrew.casks = [ "notion" ];

  home.programs.git.settings.user = {
    name = "Alex";
    email = "alex@example.com";
  };
  home.programs.ghostty.settings.font-size = 14;
}
```

Run `just switch` from the repo to apply your changes. Use `just check` to check the configuration without applying it.
