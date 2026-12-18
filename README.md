# nix

NixOS + home-manager config for my machines, replacing my apt/curl-based
[dotfiles](https://github.com/OctavioBR/dotfiles) setup.

| Host      | Machine  |
|-----------|----------|
| `ghost`   | desktop  |
| `spectre` | notebook |

```
flake.nix          inputs: nixpkgs 26.11, home-manager 26.11, pure prompt fork
nixos/             shared system config for every host: boot, locale, KDE Plasma, audio, shell, 1Password
hosts/<name>/      per-machine: hostname, stateVersion, drivers, hardware-configuration.nix
home/              home-manager: packages, zsh, git, ssh, tmux, terminals, tools
home/files/        the dotfiles themselves, sourced by the modules above
```

## Install on a fresh NixOS

```sh
nix-shell -p git
git clone https://github.com/OctavioBR/nix ~/Code/github.com/octaviobr/nix
cd ~/Code/github.com/octaviobr/nix
MACHINE=ghost   # or spectre
nixos-generate-config --show-hardware-config > hosts/$MACHINE/hardware-configuration.nix
git add hosts/$MACHINE/hardware-configuration.nix   # flakes only see tracked files
sudo nixos-rebuild switch --flake .#$MACHINE
```

Clone it to exactly that path: Claude settings, htop and micro configs are
symlinked to the checkout so the apps can write to them.

Then restore the SSH key (see below), run `claude` to log in, and sign in to
VS Code Settings Sync for its settings and keybindings.

## Day to day

```sh
sudo nixos-rebuild switch --flake .            # apply changes (uses the machine's hostname)
nix flake update && sudo nixos-rebuild switch --flake .   # upgrade everything
nix flake update pure                          # pull new commits from the prompt fork
```

Upgrading runtimes (node, go, jdk, python, terraform) is just `nix flake update`.
For a project pinned to an older version, use a per-project `devShell` + direnv
rather than nvm/sdkman/tfswitch.

## SSH key

The private key is a normal file, `~/.ssh/id_ed25519`, and never in this repo
(anything Nix manages is world-readable in `/nix/store`). It must have a passphrase:

```sh
ssh-keygen -p -f ~/.ssh/id_ed25519
```

An ssh-agent runs in each session: the first `ssh`/`git` use asks for the
passphrase (KDE can keep it in KWallet), then the key stays unlocked until logout.
Each switch resets `~/.ssh` to 700 and the private keys to 600.

To get the key onto a new machine, copy it over (`scp`, USB), or keep a copy in
1Password and run:
`op read "op://Private/<item>/private key?ssh-format=openssh" > ~/.ssh/id_ed25519 && chmod 600 ~/.ssh/id_ed25519`

## Other secrets

Read them from 1Password at runtime, e.g. `op run --env-file=.env -- <cmd>`, where
`.env` holds `op://` references instead of values. `~/.secretenv` is still sourced if it exists.

## Home only (other distros)

`nix run home-manager/release-26.11 -- switch --flake .#octavio`
