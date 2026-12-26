# 1Password desktop app

Nix installs the app, the `op` CLI and the polkit policy (`nixos/default.nix`), and starts the app in the tray at login (`home/tools.nix`). The settings below are set by hand, once per machine.

## One-time setup

1. Sign in: open 1Password on the phone > click on the profile in the top left corner > scan QR code.
2. Open Settings and apply the values below.

| Setting | Value | Key |
|---|---|---|
| Unlock using system authentication | on | `security.authenticatedUnlock.enabled` |
| Require account password | every 30 days | `security.authenticatedUnlock.requireAccountPasswordAfter` = `thirty-days` |
| Auto-lock when idle | never | `security.autolock.minutes` = `-1` |
| Clear clipboard automatically | off | `security.clipboard.clearAfter` |
| Hold to toggle revealed fields | on | `security.holdToggleReveal` |
| Connect with the browser extension | on | `browsers.extension.enabled` |
| Integrate with 1Password CLI | on | `developers.cliSharedLockState.enabled` |

On spectre, enroll a fingerprint first (`fprintd-enroll`) to unlock with it.

3. Check that the CLI is connected: `op vault list`

## Why the settings aren't in Nix

They live in `~/.config/1Password/settings/settings.json`, where every value has a matching entry under `authTags`, apparently a signature. Values written from outside the app may be reverted at launch, and a file copied from another machine may be rejected.

Never add the `.sqlite` files from `~/.config/1Password` to this repo: they hold app and account data, and `/nix/store` is world-readable.
