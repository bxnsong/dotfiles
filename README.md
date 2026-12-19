# dotfiles

## Install

1. Sign in as the account that will own the configuration.
2. Run `curl -fsSL https://install.determinate.systems/nix | sh -s -- install`. Choose **No** when offered Determinate Nix.
3. Reopen the terminal and run `git clone https://github.com/bxnsong/dotfiles.git && cd dotfiles`.
4. For a new machine, [add a host](#add-a-host) first. For an existing machine, use its registered name below.
5. Run the command for your platform, replacing the example names with yours.
   - **macOS** — `sudo nix run github:nix-darwin/nix-darwin/master#darwin-rebuild -- switch --flake .#seol`
   - **WSL** — `nix run github:nix-community/home-manager/master -- switch --flake .#ben`
6. Reopen the terminal. Run `just check` to evaluate every host and `just switch` to apply the current machine's configuration.

**macOS removes unlisted Homebrew packages on switch.** Review the shared and host-specific casks before installing.

## Add a host

Create one file per machine. Only `username` is required. Put Home Manager settings under `home` on either platform and macOS system settings under `darwin`.

On macOS, use the name from `scutil --get LocalHostName`. For example, `hosts/darwin/nova.nix` creates the target `.#nova`.

```nix
{
  username = "alex";
  darwin.homebrew.casks = [ "notion" ];
  home.programs.git.settings.user = {
    name = "Alex";
    email = "alex@example.com";
  };
}
```

On Linux or WSL, use `hostname -s`. A file named `hosts/linux/nova.nix` containing `{ username = "alex"; }` creates `.#alex@nova`. Set `default = true;` on at most one Linux host per user to also provide `.#alex` as a fallback. The existing `.#ben` points to `.#ben@san`.

The default systems are `aarch64-darwin` and `x86_64-linux`. Set `system` alongside `username` to override one. For settings that need `pkgs` or `config`, use a module function as in [seol.nix](hosts/darwin/seol.nix) or [san.nix](hosts/linux/san.nix).

Add the host file to Git before evaluating, for example `git add hosts/darwin/nova.nix`. The flake discovers tracked files automatically on your local branch.

### Migrating a local branch

Move the username and any system override from `flake.nix` into the host file. The flake no longer loads `home/<hostname>.nix` automatically. Move that module under `home` and adjust relative paths, or keep it with an explicit import such as `home = ../../home/nova.nix;`. Run `just check` before switching.
