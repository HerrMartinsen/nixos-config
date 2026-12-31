{
  config,
  lib,
  ...
}:
let
  hmp = config.my.homeManager.profile;
in
{
  options.my.homeManager.profile = lib.mkOption {
    type = lib.types.enum [
      "server"
      "desktop"
    ];
  };
  config = {
    my.homeManager.vscode.enable = hmp == "desktop";
    home = {
      username = "martin";
      homeDirectory = "/home/martin";
      stateVersion = "25.05";
    };
    # pkgs (overlays, allowUnfree) come from NixOS via home-manager.useGlobalPkgs
    programs.home-manager.enable = true;
  };
  # clipboard history: noctalia's built-in service (Super+V)
  imports = [
    ./claude-desktop.nix
    ./helix.nix
    ./hyprland.nix
    ./kitty.nix
    ./noctalia.nix
    ./ssh.nix
    ./vscode.nix
  ];
}
