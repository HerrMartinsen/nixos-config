{ ... }:
{
  imports = [ ../../modules/home-manager ];
  my.homeManager.profile = "desktop";

  programs.git = {
    enable = true;
    settings = {
      diff.tool = "kitty";
      diff.guitool = "kitty.gui";
      difftool = {
        prompt = false;
        trustExitCode = true;
        kitty.cmd = "kitten diff $LOCAL $REMOTE";
        "kitty.gui".cmd = "kitty kitten diff $LOCAL $REMOTE";
      };
      alias.kd = "difftool --no-symlinks --dir-diff";
    };
  };
  # The daemon comes from programs.kdeconnect (NixOS: package, firewall,
  # XDG autostart + D-Bus activation); only the tray indicator lives here.
  services.kdeconnect.indicator = true;
}
