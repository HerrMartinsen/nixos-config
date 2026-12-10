# Rebuilding a server over SSH

For hosts you can only reach over SSH (e.g. `hera`). The idea: activate the
new generation **without** making it the boot default, arm an automatic
reboot as a dead-man switch, and only commit to it once a fresh SSH login
works. If you lock yourself out, the reboot brings the host back on the
previous generation.

Requires that the host can boot unattended (no LUKS passphrase prompt).

## Steps

1. **Start a tmux session** so a dropped SSH connection can't kill the
   activation halfway through:

   ```bash
   nix shell nixpkgs#tmux -c tmux
   ```

2. **Pull and build.** Nothing is activated yet; `nh` prints a package diff.

   ```bash
   cd ~/nixos-config && git pull && nh os build
   ```

3. **Arm the dead-man switch.** Reboots in 10 minutes unless cancelled:

   ```bash
   sudo systemd-run --on-active=10min --unit=rollback-reboot systemctl reboot
   ```

4. **Activate without touching the bootloader:**

   ```bash
   nh os test
   ```

5. **From another machine, open a *new* SSH session** to prove you can
   still get in:

   ```bash
   ssh hera true && echo ok
   ```

6. **If that worked, disarm and make it permanent:**

   ```bash
   sudo systemctl stop rollback-reboot.timer
   nh os switch
   ```

If step 5 fails, do nothing: the timer reboots the host into the old
generation.

## Notes

- A new kernel only takes effect after the next reboot.
- `system.autoUpgrade` on servers pulls from GitHub, not the local checkout,
  so push before expecting the weekly upgrade to pick changes up. It does not
  reboot (`allowReboot` is off).
- Check the upgrade timer with `systemctl list-timers nixos-upgrade`.
