# Writes ~/.ssh/config. Keys inside a block are upstream ssh_config(5) names.
{ ... }:
let
  mainKey = "~/.ssh/id_ed25519_yoga_nixos";
in
{
  programs.ssh = {
    enable = true;
    # don't inject home-manager's legacy defaults into `Host *`
    enableDefaultConfig = false;
    settings = {
      "github.com" = {
        HostName = "github.com";
        User = "git";
        IdentityFile = mainKey;
        IdentitiesOnly = true;
      };
      "gitlab.oth-regensburg.de" = {
        HostName = "gitlab.oth-regensburg.de";
        User = "git";
        IdentityFile = mainKey;
        IdentitiesOnly = true;
      };
      "im-kigs" = {
        HostName = "im-kigs.oth-regensburg.de";
        IdentityFile = mainKey;
      };
      "sappzoltura.oth-regensburg.de" = {
        HostName = "sappzoltura.oth-regensburg.de";
        User = "git";
        IdentityFile = "~/.ssh/sappz_gitea";
        IdentitiesOnly = true;
      };
      "hera" = {
        HostName = "192.168.1.184";
        IdentityFile = mainKey;
      };
    };
  };
}
