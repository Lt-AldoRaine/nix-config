{ config, pkgs, ... }:
let
  wallpaperDir = "${config.var.configDirectory}/themes/style/wallpapers";
  defaultWallpaper = "${wallpaperDir}/Enfield.gif";
in
{
  home.packages = [ pkgs.awww ];

  systemd.user.services.awww-daemon = {
    Unit = { Description = "awww wallpaper daemon"; };
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.awww}/bin/awww-daemon";
      ExecStartPost = "-${pkgs.awww}/bin/awww img ${defaultWallpaper} --transition-type none";
      ExecStop = "${pkgs.awww}/bin/awww kill";
      Restart = "on-failure";
    };
    Install = { WantedBy = [ config.wayland.systemd.target ]; };
  };
}
