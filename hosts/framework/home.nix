{ ... }:
{
  imports = [ ../../modules/home-manager ];
  my.homeManager.profile = "desktop";

  services.wluma = {
    enable = true;
    settings = {
      als.iio = {
        path = "/sys/bus/iio/devices";
        thresholds = {
          "0" = "night";
          "20" = "dark";
          "80" = "dim";
          "250" = "normal";
          "500" = "bright";
          "800" = "outdoors";
        };
      };
      output.backlight = [
        {
          name = "eDP-1";
          path = "/sys/class/backlight/amdgpu_bl1";
          # also factors in how bright the screen content is; "none" = ambient light only
          capturer = "wayland";
        }
      ];
      keyboard = [
        {
          name = "keyboard-framework";
          path = "/sys/class/leds/chromeos::kbd_backlight";
        }
      ];
    };
  };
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
}
