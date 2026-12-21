# Secure boot LUKS

Goal: spectre boots straight to SDDM without asking for the LUKS passphrase. The TPM unlocks the disk only when Secure Boot is on with my own keys, so the boot chain hasn't been tampered with. The LUKS passphrase stays enrolled as a fallback.

> [!NOTE]
> Config lives in the nix repo: `flake.nix` (`lanzaboote` input, v1.2.0) and `hosts/spectre/default.nix`. Spectre's LUKS partition is `/dev/nvme0n1p6`.

## How it works

- Stock NixOS can't boot with Secure Boot on because its bootloader and kernels aren't signed. **Lanzaboote** replaces systemd-boot and signs everything with my own keys, created and enrolled with `sbctl`.
- The TPM keeps a copy of the LUKS key sealed to **PCR 7**, which measures the Secure Boot state and the enrolled keys. If Secure Boot is turned off or the keys change, the TPM won't release the key, and I get the passphrase prompt instead.
- NixOS 26.11 uses the systemd initrd by default, which is what makes `tpm2-device=auto` work. No extra option is needed for it.

## Config

```nix
# hosts/spectre/default.nix
imports = [ ./hardware-configuration.nix inputs.lanzaboote.nixosModules.lanzaboote ];

boot.loader.systemd-boot.enable = lib.mkForce false;
boot.lanzaboote = {
  enable = true;
  pkiBundle = "/var/lib/sbctl";
};
environment.systemPackages = [ pkgs.sbctl ];

boot.initrd.luks.devices."luks-e1b58b34-1271-41e0-a71d-86569a1a6a4a".crypttabExtraOpts = [
  "tpm2-device=auto"
];
```

## Setup (one time, in order)

1. **Create the Secure Boot keys.** This must come **before** the rebuild, or lanzaboote can't sign the boot files and the install fails.

   ```
   nix shell nixpkgs#sbctl -c sudo sbctl create-keys
   ```

   Back up `/var/lib/sbctl` to 1Password. Without these keys I can't sign new boot entries. The archive goes straight from `tar` into `op`, so it never sits on disk unencrypted:

   ```bash
   sudo tar -czf - -C /var/lib sbctl \
   | op document create - --file-name sbctl.tar.gz --title "spectre sbctl keys" --vault Private

   # check the backup
   op document get "spectre sbctl keys" | tar -tzf -
   ```

2. **Rebuild and check the signatures.**

   ```bash
   sudo nixos-rebuild switch --flake .#spectre
   sudo sbctl verify
   ```

   The lanzaboote files should show as signed. Leftover kernel `*.efi` files from systemd-boot showing as unsigned are fine.

3. **Reboot with Secure Boot still off.** This confirms lanzaboote boots. The LUKS prompt still appears at this point.

4. **Put Secure Boot into Setup Mode.** In the BIOS, clear or delete the Secure Boot keys (sometimes called "Reset to Setup Mode" or "Clear all Secure Boot keys"). Leave Secure Boot **off** for now and boot into NixOS.

5. **Enroll my keys.**

   ```bash
   sudo sbctl status                  # should say: Setup Mode ✓ Enabled
   sudo sbctl enroll-keys --microsoft
   ```

   `--microsoft` keeps Microsoft's keys too. Without them, firmware option ROMs (GPU, Thunderbolt) and any other OS on the disk may fail to load.

6. **Turn Secure Boot on** in the BIOS, then boot and check:

   ```bash
   bootctl status   # Secure Boot: enabled (user)
   ```

7. **Enroll the TPM** (asks for the current LUKS passphrase):

   ```bash
   sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 /dev/nvme0n1p6
   ```

8. **Reboot.** There should be no LUKS prompt, only SDDM.

## Verify

- `sudo systemd-cryptenroll /dev/nvme0n1p6` lists both a `password` slot and a `tpm2` slot.
- Negative test: turn Secure Boot off, or edit the kernel command line at boot. The LUKS passphrase prompt should come back.

## Recovery

- **TPM unlock fails** (firmware update, BIOS reset, keys changed): the passphrase prompt appears and I can boot normally. Then re-seal:

  ```bash
  sudo systemd-cryptenroll --wipe-slot=tpm2 --tpm2-device=auto --tpm2-pcrs=7 /dev/nvme0n1p6
  ```

- **Secure Boot refuses to boot**: disable Secure Boot in the BIOS. Lanzaboote images also boot with Secure Boot off.
- **Reinstall or new disk**: restore `/var/lib/sbctl` from 1Password before rebuilding, or create new keys and enroll them again (steps 1–7).

  ```bash
  op document get "spectre sbctl keys" | sudo tar -xzf - -C /var/lib
  ```

## Optional hardening

- Set a BIOS admin password, so nobody can turn Secure Boot off or clear the keys without it.
- Add a TPM PIN (`--tpm2-with-pin=yes` on `systemd-cryptenroll`) to protect against attacks on the TPM itself. The trade-off: I'd be typing two things at boot again.
