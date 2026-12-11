# Graphical machines (Hyprland + noctalia). Hardware specifics stay in hosts/<name>/.
{
  pkgs,
  inputs,
  hostname,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  imports = [
    inputs.spicetify-nix.nixosModules.spicetify
    inputs.noctalia-greeter.nixosModules.default
    inputs.luciole.nixosModules.default
    inputs.nix-index-database.nixosModules.nix-index
    ./fonts.nix
    ./hyprland.nix
    ./noctalia.nix
    ./office.nix
    ./plymouth.nix
    ./spotify-wayland.nix
    ./yubikey.nix
  ];

  # Offload builds to hera when it is reachable (nix.sshServe user on hera).
  nix.distributedBuilds = true;
  nix.buildMachines = [
    {
      hostName = "192.168.1.184";
      system = "x86_64-linux";
      protocol = "ssh-ng";
      sshUser = "nix-ssh";
      sshKey = "/root/.ssh/id_ed25519_yoga_remote_builder";
      maxJobs = 9;
      speedFactor = 2;
      supportedFeatures = [
        "nixos-test"
        "benchmark"
        "big-parallel"
        "kvm"
      ];
      publicHostKey = "c3NoLWVkMjU1MTkgQUFBQUMzTnphQzFsWkRJMU5URTVBQUFBSUVYOTk4eXBKVHlKcXdMZHE1K1RlMEFUOU91Umt4SkxsejNuckRsQit0dGEgcm9vdEBoZXJhCg==";
    }
  ];

  nix.settings = {
    substituters = [
      "https://cache.nixos.org/"
      "https://nix-community.cachix.org"
      "https://ros.cachix.org"
      "https://noctalia.cachix.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "ros.cachix.org-1:dSyZxI8geDCJrwgvCOHDoAfOm5sV1wCPjBkKL+38Rvo="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
    builders-use-substitutes = true;
    # Fail fast when hera is unreachable (away from home) and build locally.
    connect-timeout = 5;
  };

  users.users.martin.extraGroups = [
    "networkmanager"
    "input"
  ];

  home-manager.users.martin.imports = [
    ../../hosts/${hostname}/home.nix
    inputs.noctalia.homeModules.default
  ];

  environment.variables = {
    NIXOS_OZONE_WL = "1";
    NH_ELEVATION_STRATEGY = "run0";
  };
  environment.etc."udisks2/mount_options.conf".text = ''
    [defaults]
    ntfs:driver=ntfs3g
  '';

  environment.systemPackages = with pkgs; [
    wireguard-tools
    kdePackages.dolphin
    nautilus

    karere
    spotify-player

    zulip
    feh
    gimp3
    playerctl
    magic-wormhole-rs
    obsidian

    openfortivpn

    # zotero
    blender
    atril

    xauth
    signal-desktop

    remmina

    qt6Packages.qtstyleplugin-kvantum
    adwaita-icon-theme

    claude-code
    inputs.claude-desktop-nix.packages.${system}.default

    eduvpn-client

    euro-office-desktopeditors

    discord
    prismlauncher
  ];

  services = {
    # mDNS: resolve *.local names and discover network printers
    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
    # CUPS; driverless (IPP Everywhere / AirPrint) printers are found via avahi.
    # Add model-specific drivers to `printing.drivers` if a printer needs them.
    printing.enable = true;
    blueman.enable = true;
    gvfs.enable = true;
    gnome.gnome-keyring.enable = true;
    locate.enable = true;
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
    onedrive.enable = true;
    udisks2.enable = true;
  };

  security = {
    polkit.enable = true;
    rtkit.enable = true;
    pam.services.greetd.enableGnomeKeyring = true;
  };

  programs = {
    atuin = {
      enable = true;
      settings.auto_sync = false;
    };
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    # Prebuilt weekly nix-index database (command-not-found + `, <cmd>`),
    # no need to run `nix-index` yourself.
    nix-index-database.comma.enable = true;
    firefox.enable = true;
    thunderbird.enable = true;
    luciole.enable = true;
    steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };
    seahorse.enable = true;
    spicetify =
      let
        spicePkgs = inputs.spicetify-nix.legacyPackages.${system};
      in
      {
        enable = true;
        theme = spicePkgs.themes.catppuccin;
        colorScheme = "mocha";
        spotifyLaunchFlags = "--enable-features=UseOzonePlatform --ozone-platform=wayland";
        enabledExtensions = with spicePkgs.extensions; [
          catJamSynced
        ];
      };
    ssh = {
      extraConfig = "
        Host github.com
          HostName github.com
          User git
          IdentityFile ~/.ssh/id_ed25519_yoga_nixos
          IdentitiesOnly yes

        Host gitlab.oth-regensburg.de
          HostName gitlab.oth-regensburg.de
          User git
          IdentityFile ~/.ssh/id_ed25519_yoga_nixos
          IdentitiesOnly yes

        Host gralab-05
          HostName gralab-05.oth-regensburg.de
          IdentityFile ~/.ssh/id_ed25519_yoga_nixos
          ForwardX11 yes
          XAuthLocation /run/current-system/sw/bin/xauth

        Host im-kigs
          HostName im-kigs.oth-regensburg.de
          IdentityFile ~/.ssh/id_ed25519_yoga_nixos

        Host sappzoltura.oth-regensburg.de
          HostName sappzoltura.oth-regensburg.de
          User git
          IdentityFile ~/.ssh/sappz_gitea
          IdentitiesOnly yes

    ";
    };
    starship.enable = true;
  };

  hardware.bluetooth.enable = true;
  hardware.graphics.enable = true;

  xdg.portal = {
    extraPortals = [ inputs.luciole.packages.${system}.default ];
    config.hyprland = {
      default = [
        "hyprland"
        "gtk"
      ];
      "org.freedesktop.impl.portal.FileChooser" = [
        "luciole"
        "gtk"
      ];
    };
  };
}
