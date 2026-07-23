# waypaper is just a thumbnail-grid picker UI here (backend = none). Once a
# wallpaper is selected, its post_command hands off to wallpaper-cycle --set,
# which runs the same awww/wallust/hyprpanel pipeline as the old cycle hotkey
# (see the wallust module for wallpaper-cycle itself).
{ config, pkgs, ... }:
let
  wallpaperDir = "${config.var.configDirectory}/themes/style/wallpapers";

  waypaperConfig = pkgs.writeText "waypaper-config.ini" ''
    [Settings]
    backend = awww
    folder = ${wallpaperDir}
    fill = fill
    sort = name
    post_command = wallpaper-cycle --set $wallpaper
  '';
in {
  home.packages = [ pkgs.waypaper ];

  xdg.configFile."waypaper/config.ini".source = waypaperConfig;
}
