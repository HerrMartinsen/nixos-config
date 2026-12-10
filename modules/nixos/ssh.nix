# SSH client side, all hosts. The SSH server lives in server.nix.
{ ... }:
{
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
  # gnome-keyring turns this on by default; two agents race for SSH_AUTH_SOCK.
  services.gnome.gcr-ssh-agent.enable = false;
}
