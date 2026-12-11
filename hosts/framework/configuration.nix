# Framework 13 (AMD AI 300). Role: desktop (see modules/nixos/desktop.nix).
{ inputs, ... }:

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

  system.stateVersion = "25.05";
}
