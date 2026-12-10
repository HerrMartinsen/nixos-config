# Home server + remote builder for framework. Role: server (see modules/nixos/server.nix).
{ ... }:

{
  imports = [ ./hardware-configuration.nix ];

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  # martin must be trusted for framework to use hera as a remote build machine
  nix.settings.trusted-users = [ "martin" ];

  # dedicated passphrase-less key for nix-daemon (root) on framework to use hera as a remote builder
  users.users.martin.openssh.authorizedKeys.keyFiles = [
    ../../keys/id_ed25519_yoga_remote_builder.pub
  ];

  programs.ssh.extraConfig = "
        Host github.com
          HostName github.com
          User git
          IdentityFile ~/.ssh/id_ed25519_yoga_nixos
          IdentitiesOnly yes
      ";

  # Deploys whatever is pushed to main; flake.lock only changes when you push an update.
  system.autoUpgrade = {
    enable = true;
    flake = "github:HerrMartinsen/nixos-config#hera";
    dates = "weekly";
  };

  # Confirm against `nixos-version` on the install ISO before installing.
  system.stateVersion = "25.11";
}
