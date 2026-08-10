{ config, pkgs, ... }:
let
  wallpaperDir = "${config.var.configDirectory}/themes/style/wallpapers";
  defaultWallpaper = "${wallpaperDir}/Enfield.gif";
  awwwInit = pkgs.writeShellScript "awww-init-wallpaper" ''
    set -euo pipefail
    state="''${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/wallpaper-path.txt"
    img="${defaultWallpaper}"
    if [[ -f "$state" ]]; then
      read -r candidate <"$state" || true
      if [[ -n "''${candidate:-}" && -f "$candidate" ]]; then
        img="$candidate"
      fi
    fi
    exec ${pkgs.awww}/bin/awww img "$img" --transition-type none
  '';
in
{
  home.packages = [ pkgs.awww ];

  systemd.user.services.awww-daemon = {
    Unit = { Description = "awww wallpaper daemon"; };
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.awww}/bin/awww-daemon";
      ExecStartPost = "-${awwwInit}";
      ExecStop = "${pkgs.awww}/bin/awww kill";
      Restart = "on-failure";
    };
    Install = { WantedBy = [ config.wayland.systemd.target ]; };
  };
}
