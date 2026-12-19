# dotfiles

## Hostnames

| Hostname | Platform | Description |
| -------- | -------- | ----------- |
| `seol`   | macOS    | Personal    |
| `san`    | WSL      | Personal    |

## Configuration

`home/default.nix` imports the shared Home Manager modules for both hosts.

| File | Settings |
| --- | --- |
| `home/luna.nix` | Shared Luna colours, ANSI mappings and diff highlights |
| `home/shell.nix` | Zsh, Starship, fzf, Bat and command-line tools |
| `home/terminal.nix` | Ghostty and Zellij |
| `home/git/default.nix` | Git, GitHub CLI, Delta, Difftastic and Lazygit |
| `home/development.nix` | Neovim, Codex and development toolchains |
| `home/default.darwin.nix` | macOS apps and package overrides |
| `home/omniwm/settings.luau` | Workspaces, number shortcuts and window gaps |
| `home/omniwm/init.luau` | Keybindings and window actions |
| `home/omniwm/shell.luau` | Top bar layout and widgets |
| `home/omniwm/default.nix` | Bar height, Geist fonts and Home Manager integration |
| `home/seol.nix`, `home/san.nix` | Host-specific Home Manager settings |

Home Manager substitutes `BAR_HEIGHT` in both `settings.luau` and `shell.luau`. Edit `barHeight` in `home/omniwm/default.nix` to keep the bar and top gap in sync.

System-wide macOS settings, JankyBorders and Homebrew live in `hosts/common/darwin.nix`. Additional casks for `seol` live in `hosts/darwin/seol.nix`.

Edit `colors` in `home/luna.nix` and run `just switch` to update Ghostty, Zellij, Starship, fzf, Bat, Lazygit and Neovim. For example, `func` sets the blue accent and `signal` sets the warm accent. Delta and OmniWM use their own Catppuccin themes.

## Mac

- [ ] `sudo scutil --set LocalHostName <hostname>`
- [ ] `git clone https://github.com/bxnsong/dotfiles.git && cd dotfiles`
- [ ] Install Determinate Nix: `curl -fsSL https://install.determinate.systems/nix | sh -s -- install`
  - say **NO** to the first prompt (asking you to install Determinate)
- [ ] `sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .`

### Raycast

- [ ] Might need to run `just switch` after initial install to set up Raycast keybindings
- [ ] `open /Users/ben/Applications/Home\ Manager\ Apps/Raycast.app` (since we have no cmd+space right now)

### Wallpaper

Home Manager sets `data/wallpapers/1.jpg` with desktoppr on first activation. Change the default in `home/default.darwin.nix` or use `desktoppr` to set a different wallpaper manually.

## WSL

- [ ] `git clone https://github.com/bxnsong/dotfiles.git && cd dotfiles`
- [ ] Install Determinate Nix: `curl -fsSL https://install.determinate.systems/nix | sh -s -- install`
  - say **NO** to the first prompt (asking you to install Determinate)
- [ ] `nix run home-manager/master -- switch --flake .#ben`
- [ ] might need to change shell to zsh in /etc/shells

## Just (after initial install)

| Command | What it does |
| --- | --- |
| `just check` | Checks formatting with nixfmt, lints with Statix and evaluates both hosts without activating either one. |
| `just switch` | Applies the current host's configuration using the existing `flake.lock`. |
| `just update` | Updates `flake.lock`, checks both hosts and switches the current host. On macOS it then runs `brew upgrade` against the newly activated taps. |
| `just clean` | Prunes old macOS system or WSL Home Manager generations with a 30-day cutoff, then garbage-collects unreferenced Nix store paths. |

On macOS, switching still installs newly declared Homebrew packages and removes unlisted ones. It skips automatic updates and upgrades. Apps that update themselves can still do so.

If an update fails, inspect `git diff -- flake.lock` before retrying. Cleanup is separate from updates because you lose the ability to roll back to pruned generations.

## SSH key for Git (if we intend on editing)

- [ ] Generate GitHub SSH key
  - `ssh-keygen -t ed25519 -C "<email>"`
- [ ] `git remote set-url origin git@github.com:bxnsong/dotfiles.git`
