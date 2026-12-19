# dotfiles

1. Sign in as `ben`.
2. Run `curl -fsSL https://install.determinate.systems/nix | sh -s -- install`. Choose **No** when offered Determinate Nix.
3. Reopen the terminal.
4. Run `git clone https://github.com/bxnsong/dotfiles.git && cd dotfiles`.
5. Run the command for your machine.
   - **macOS** (removes unlisted Homebrew packages) — `sudo scutil --set LocalHostName seol && sudo nix run github:nix-darwin/nix-darwin/master#darwin-rebuild -- switch --flake .#seol`
   - **WSL** — `nix run github:nix-community/home-manager/master -- switch --flake .#ben`
6. Reopen the terminal. For later changes, run `just switch` from the repo.
