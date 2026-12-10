{ pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  # martin must be trusted for yoga to use hera as a remote build machine
  nix.settings.trusted-users = [ "martin" ];

  users.users.martin = {
    isNormalUser = true;
    description = "Martin";
    extraGroups = [ "wheel" ];
  };
  # dedicated passphrase-less key for nix-daemon (root) on yoga to use hera as a remote builder
  users.users.martin.openssh.authorizedKeys.keyFiles = [
    ../../keys/id_ed25519_yoga_remote_builder.pub
  ];

  environment.variables = {
    EDITOR = "hx";
  };

  environment.systemPackages = with pkgs; [
    htop
    wget
    helix
  ];

  programs = {
    git.enable = true;
    nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep-since 2d --keep 30";
      };
      flake = "/home/martin/nixos-config";
    };
    ssh.extraConfig = "
        Host github.com
          HostName github.com
          User git
          IdentityFile ~/.ssh/id_ed25519_yoga_nixos
          IdentitiesOnly yes
      ";
  };

  # Deploys whatever is pushed to main; flake.lock only changes when you push an update.
  system.autoUpgrade = {
    enable = true;
    flake = "github:HerrMartinsen/nixos-config#hera";
    dates = "weekly";
  };

  my.modules.ssh.profile = "server";

  # Confirm against `nixos-version` on the install ISO before installing.
  system.stateVersion = "25.11";
}
