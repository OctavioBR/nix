# nix

NixOS + home-manager config for my machines.

| Host      | Machine  |
|-----------|----------|
| `ghost`   | desktop  |
| `spectre` | notebook |

```
flake.nix          inputs: nixpkgs 26.11, home-manager 26.11
nixos/             shared system config for every host: boot, locale, KDE Plasma, audio, shell, 1Password
hosts/<name>/      per-machine: hostname, stateVersion, drivers, hardware-configuration.nix
home/              home-manager: packages, zsh, git, ssh, tmux, terminals, tools, Plasma settings
home/files/        the dotfiles themselves, sourced by the modules above
```

## Install on a fresh NixOS

```sh
nix-shell -p git
git clone https://github.com/OctavioBR/nix ~/Code/github.com/octaviobr/nix
cd ~/Code/github.com/octaviobr/nix
sudo nixos-rebuild switch --flake .#spectre # or ghost
```

Clone it to exactly that path: Claude settings, htop and micro configs are
**symlinked** to the checkout so the apps can write to them.

**Manual steps at first setup**:
- Sign and apply 1Password app settings: [docs/1password.md](docs/1password.md)
- Sync Brave browser
- Filter 1password extension vaults
- Sign in google
- Sign in Github + `gh auth login`
- Give nix a GitHub token so `nix flake update` isn't rate limited:
  `mkdir -p ~/.config/nix && echo "access-tokens = github.com=$(gh auth token)" >> ~/.config/nix/nix.conf && chmod 600 ~/.config/nix/nix.conf`
- Open vscode and signin sync
- Log out and back in to get the Plasma panel, theme and wallpaper, then set the
  tray widgets: [docs/plasma.md](docs/plasma.md#set-by-hand)
- <kbd>spectre</kbd>: enroll a fingerprint for the lock screen: `fprintd-enroll`

## Day to day

Run `./upgrade` to update `flake.lock`, build the system and show the diff.
Enter `y`, `Y` or `yes` to switch. Any other response skips the switch and
leaves the updated lock file and build result in place.

To run the steps manually, use

```sh
nix flake update                      # upgrade flake.lock
nixos-rebuild build --flake .         # build into ./result
nvd diff /run/current-system ./result # review what changes
sudo nixos-rebuild switch --flake .   # apply changes (uses machine's hostname)
```

Upgrading runtimes (node, go, jdk, python, terraform) is just `nix flake update`.
For a project pinned to an older version, use a per-project `devShell` + direnv.

KDE Plasma settings, and how to capture changes made in System Settings: [docs/plasma.md](docs/plasma.md)

## SSH key

To get private key onto a new machine, copy it over from 1Password:

```sh
op document get "SSH (ed25519)" --vault Private --out-file ~/.ssh/id_ed25519
```

## Home only (other distros)

`nix run home-manager/release-26.11 -- switch --flake .#octavio`
