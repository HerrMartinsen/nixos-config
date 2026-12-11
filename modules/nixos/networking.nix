{ hostname, ... }:
{
  networking = {
    hostName = hostname;
    # Wi-Fi power saving is chip-specific: set per host.
    networkmanager.enable = true;
  };
}
