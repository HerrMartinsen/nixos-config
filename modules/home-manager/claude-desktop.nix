# Claude Desktop downloads its own claude binary on every update to
# ~/.config/Claude/claude-code/<version>/<hash>/claude. This service replaces
# each downloaded binary with a symlink to the claude-code from the system
# profile, so Desktop runs the store version.
{ pkgs, ... }:
let
  dir = "%h/.config/Claude/claude-code";
  target = "/run/current-system/sw/bin/claude";
  relink = pkgs.writeShellApplication {
    name = "claude-desktop-relink";
    runtimeInputs = with pkgs; [
      coreutils
      findutils
      inotify-tools
    ];
    text = ''
      dir="$1"
      fix() {
        find "$dir" -mindepth 3 -maxdepth 3 -type f -name claude -print0 \
          | while IFS= read -r -d "" f; do
              ln -sfn ${target} "$f"
              echo "linked $f -> ${target}"
            done
      }
      mkdir -p "$dir"
      fix
      # -r also watches version folders created later
      inotifywait -m -r -q -e close_write,moved_to --format '%f' "$dir" \
        | while IFS= read -r name; do
            if [ "$name" = claude ]; then
              # let Desktop finish writing/verifying before swapping the file
              sleep 5
              fix
            fi
          done
    '';
  };
in
{
  systemd.user.services.claude-desktop-relink = {
    Unit.Description = "Point Claude Desktop's claude binary at the system claude-code";
    Service = {
      ExecStart = "${pkgs.lib.getExe relink} ${dir}";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
