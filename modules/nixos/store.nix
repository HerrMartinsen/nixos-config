{ lib, ... }:
{
  # Max boot menu entries; also keeps /boot (ESP) from filling up.
  boot.loader.systemd-boot.configurationLimit = lib.mkDefault 30;

  # system.autoUpgrade is set per host: without `flake` it falls back to
  # channels and fails on this flake-only setup. Laptops update via nh.
  # Garbage collection: programs.nh.clean (default.nix), not nix.gc.

  nix.settings.auto-optimise-store = true;
}
