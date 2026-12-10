# Home server + remote builder for framework. Role: server (see modules/nixos/server.nix).
{ ... }:

{
  imports = [ ./hardware-configuration.nix ];

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  # Remote builder for framework. Creates the `nix-ssh` system user, which sshd
  # restricts to `nix-daemon --stdio` (no shell, no forwarding, no TTY).
  # It is a trusted Nix user, which remote builds need.
  nix.sshServe = {
    enable = true;
    protocol = "ssh-ng";
    write = true;
    trusted = true;
    # passphrase-less key used by nix-daemon (root) on framework
    keys = [ (builtins.readFile ../../keys/id_ed25519_yoga_remote_builder.pub) ];
  };

  # Deploys whatever is pushed to main; flake.lock only changes when you push an update.
  system.autoUpgrade = {
    enable = true;
    flake = "github:HerrMartinsen/nixos-config#hera";
    dates = "weekly";
  };

  # Confirm against `nixos-version` on the install ISO before installing.
  system.stateVersion = "25.11";
}
