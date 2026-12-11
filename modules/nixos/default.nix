# Shared by every host. Role-specific config lives in desktop.nix / server.nix.
{ pkgs, inputs, ... }:
{
  imports = [
    ./localization.nix
    ./networking.nix
    ./ssh.nix
    ./store.nix
  ];

  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  users.users.martin = {
    isNormalUser = true;
    description = "Martin";
    extraGroups = [ "wheel" ];
  };

  environment.variables.EDITOR = "hx";
  environment.systemPackages = with pkgs; [
    htop
    btop
    unzip
    wget
    yazi
    bat
    helix
    kitty
  ];

  programs = {
    git.enable = true;
    nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep-since 7d --keep 30";
      };
      flake = "/home/martin/nixos-config";
    };
  };

  # Users are added per role (see desktop.nix).
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    backupFileExtension = "backup";
  };
}
