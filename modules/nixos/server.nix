# Headless machines reached over SSH.
{ ... }:
{
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  users.users.martin.openssh.authorizedKeys.keyFiles = [
    ../../keys/id_ed25519_yoga_nixos.pub
  ];
}
