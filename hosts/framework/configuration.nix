# Framework 13 (AMD AI 300). Role: desktop (see modules/nixos/desktop.nix).
{
  inputs,
  config,
  lib,
  ...
}:

let
  noctalia = lib.getExe' config.home-manager.users.martin.programs.noctalia.package "noctalia";
  switcher =
    args:
    [
      noctalia
      "msg"
      "window-switcher"
    ]
    ++ args;
in
{
  imports = [
    ./hardware-configuration.nix
    inputs.nixos-hardware.nixosModules.framework-amd-ai-300-series
  ];

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    # early KMS so plymouth shows on the internal display
    initrd.kernelModules = [ "amdgpu" ];
  };

  # MT7925 Wi-Fi: power saving on for battery. If you get drops or laggy
  # SSH/latency spikes, set this back to false (known mt7925e weak spot).
  networking.networkmanager.wifi.powersave = true;

  # networking.firewall.enable = false; for screen casting
  powerManagement.enable = true;

  # Fingerprint reader: allowed for sudo etc., but not at login/greeter
  # (the keyring only unlocks with a password).
  services.fprintd.enable = true;
  security.pam = {
    enable = true;
    services = {
      greetd.fprintAuth = false;
      login.fprintAuth = false;
    };
  };

  # Needed to pair Joy-Cons / Pro Controller (they don't bond properly).
  # Trade-off: also accepts unbonded HID input devices (CVE-2023-45866 class).
  hardware.bluetooth.input.General.ClassicBondedOnly = false;

  # Start edgepad after WAYLAND_DISPLAY is set
  systemd.user.services.edgepad.after = [ "graphical-session.target" ];
  services.edgepad = {
    enable = true;
    users.martin.settings = {
      edge_width = 0.05;
      sliders = [
        # left: volume
        {
          zone = "left";
          up.key = "KEY_VOLUMEUP";
          down.key = "KEY_VOLUMEDOWN";
        }
        # right: brightness
        {
          zone = "right";
          up.key = "KEY_BRIGHTNESSUP";
          down.key = "KEY_BRIGHTNESSDOWN";
        }
        # bottom: noctalia window switcher. The first step opens it, each further
        # step moves the selection; lifting the finger sends Enter (the switcher
        # has exclusive keyboard focus) to jump to the selected window.
        # A slider and swipes cannot share one edge, so there is no bottom swipe.
        {
          zone = "bottom";
          step = 0.08;
          right = switcher [ ];
          left = switcher [ "reverse" ];
          on_release.key = "KEY_ENTER";
          on_cancel = switcher [ "close" ];
        }
      ];
      gestures = [
        {
          zone = "left";
          direction = "tap";
          action.key = "KEY_MUTE";
        }
        # top: media control
        {
          zone = "top";
          direction = "tap";
          action.key = "KEY_PLAYPAUSE";
        }
        {
          zone = "top";
          direction = "left";
          action.key = "KEY_PREVIOUSSONG";
        }
        {
          zone = "top";
          direction = "right";
          action.key = "KEY_NEXTSONG";
        }
      ];
    };
  };

  system.stateVersion = "25.05";
}
