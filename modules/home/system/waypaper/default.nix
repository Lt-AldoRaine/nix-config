{ config, pkgs, ... }:
let
  wallpaperDir = "${config.var.configDirectory}/themes/style/wallpapers";

  waypaperConfig = pkgs.writeText "waypaper-config.ini" ''
    [Settings]
    backend = none
    folder = ${wallpaperDir}
    fill = fill
    sort = name
    post_command = wallpaper-cycle --set $wallpaper
  '';
in {
  home.packages = [ pkgs.waypaper ];

  xdg.configFile."waypaper/config.ini".source = waypaperConfig;
}
