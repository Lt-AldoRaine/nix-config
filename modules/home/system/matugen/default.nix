{
  config,
  pkgs,
  lib,
  ...
}:
let
  wallpaperDir = "${config.var.configDirectory}/themes/style/wallpapers";
  defaultWallpaper = "${wallpaperDir}/tokyo-night-abstract.jpg";

  hyprlandTemplate = ./templates/hyprland-colors.lua;
  kittyTemplate = ./templates/kitty-colors.conf;
  gtkTemplate = ./templates/gtk-colors.css;
  waybarTemplate = ./templates/waybar-colors.css;
  quickshellTemplate = ./templates/quickshell-colors.json;

  templateDir = "${config.xdg.configHome}/matugen/templates";

  matugenConfig = pkgs.writeText "matugen-config.toml" ''
    [config.custom_colors]
    black = { color = "#1a1b26", blend = true }
    red = { color = "#f7768e", blend = true }
    green = { color = "#9ece6a", blend = true }
    yellow = { color = "#e0af68", blend = true }
    blue = { color = "#7aa2f7", blend = true }
    magenta = { color = "#bb9af7", blend = true }
    cyan = { color = "#7dcfff", blend = true }
    white = { color = "#c0caf5", blend = true }

    [templates.hyprland]
    input_path = "${templateDir}/hyprland-colors.lua"
    output_path = "~/.config/hypr/colors.lua"
    post_hook = "hyprctl reload"

    [templates.kitty]
    input_path = "${templateDir}/kitty-colors.conf"
    output_path = "~/.config/kitty/colors.conf"
    post_hook = "killall -SIGUSR1 kitty 2>/dev/null || true"

    [templates.gtk3]
    input_path = "${templateDir}/gtk-colors.css"
    output_path = "~/.config/gtk-3.0/colors.css"

    [templates.gtk4]
    input_path = "${templateDir}/gtk-colors.css"
    output_path = "~/.config/gtk-4.0/colors.css"

    [templates.waybar]
    input_path = "${templateDir}/waybar-colors.css"
    output_path = "~/.config/waybar/colors.css"
    post_hook = "pkill -u $USER -SIGUSR2 waybar 2>/dev/null || true"

    [templates.quickshell]
    input_path = "${templateDir}/quickshell-colors.json"
    output_path = "~/.config/quickshell/config/colors.json"
  '';

  wallpaperCycle = pkgs.writeShellScriptBin "wallpaper-cycle" (
    lib.replaceStrings
      [
        "@WALLPAPER_DIR@"
        "@DEFAULT_WALLPAPER@"
      ]
      [
        wallpaperDir
        defaultWallpaper
      ]
      (builtins.readFile ./scripts/wallpaper-cycle.sh)
  );
in
{
  home.packages = with pkgs; [
    matugen
    jq
    wallpaperCycle
  ];

  xdg.configFile = {
    "matugen/config.toml".source = matugenConfig;
    "matugen/templates/hyprland-colors.lua".source = hyprlandTemplate;
    "matugen/templates/kitty-colors.conf".source = kittyTemplate;
    "matugen/templates/gtk-colors.css".source = gtkTemplate;
    "matugen/templates/waybar-colors.css".source = waybarTemplate;
    "matugen/templates/quickshell-colors.json".source = quickshellTemplate;
  };

  # Runs after the session is up so a slow/failed matugen cannot block login.
  systemd.user.services.matugen-init = {
    Unit = {
      Description = "Apply matugen colorscheme on login";
      After = [
        "graphical-session.target"
        "awww-daemon.service"
      ];
      Wants = [ "awww-daemon.service" ];
    };
    Service = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${wallpaperCycle}/bin/wallpaper-cycle --init";
    };
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
