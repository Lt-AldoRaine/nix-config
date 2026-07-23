# Waybar replaces hyprpanel (now archived/unmaintained) as the top bar.
# Bar/module accent colors come from wallust at runtime (patched into
# ~/.config/waybar/colors.css, imported by style.css below) - see the
# wallust module for the template + reload hook.
{ config, pkgs, ... }:
let
  inherit (config.var.theme.bar) position;
	inherit (config.var.theme) gaps-in gaps-out;

  # Shared shell helper: render a 10-char block bar for a 0-100 percentage.
  # Sourced (via string interpolation) at the top of every "usage" script
  # below instead of duplicating the same four lines four times.
  # NOTE: deliberately not using `tr`/`printf %*s` here - tr maps
  # byte-by-byte, not char-by-char, so it mangles multi-byte UTF-8
  # characters like these block glyphs. A plain loop is byte-safe.
  barFn = ''
    render_bar() {
      local pct=$1 width=10
      (( pct < 0 )) && pct=0
      (( pct > 100 )) && pct=100
      local filled=$(( pct * width / 100 ))
      local empty=$(( width - filled ))
      local bar="" i
      for (( i=0; i<filled; i++ )); do bar+="█"; done
      for (( i=0; i<empty; i++ )); do bar+="░"; done
      printf '%s' "$bar"
    }
  '';

  # wttr.in's "?format=" one-liner gives a compact "icon temp" string.
  # Omitting a location makes it geolocate by public IP; swap in a city
  # name here if that's inaccurate (config.var.location is a tz string
  # like "America/Chicago", not something wttr.in accepts directly).
  weatherScript = pkgs.writeShellScript "waybar-weather" ''
    curl -s 'https://wttr.in/?format=%c+%t' || echo "N/A"
  '';

  # Mullvad's CLI (already installed system-wide via
  # services.mullvad-vpn.enable in modules/nixos/system/utils/default.nix)
  # gives clean JSON: `mullvad status -j` -> {"state": "connected", ...}
  # with state one of connected/connecting/disconnecting/disconnected.
  # No on-click toggle wired here on purpose - left for you so a stray
  # click can't kill the tunnel by accident.
  vpnScript = pkgs.writeShellScript "waybar-mullvad" ''
    state="$(mullvad status -j 2>/dev/null | ${pkgs.jq}/bin/jq -r '.state // "disconnected"')"
    case "$state" in
      connected)
        echo '{"text":" Connected","class":"connected"}' ;;
      connecting|disconnecting)
        echo "{\"text\":\" $state\",\"class\":\"connecting\"}" ;;
      *)
        echo '{"text":" Disconnected","class":"disconnected"}' ;;
    esac
  '';

  # CPU usage as a block bar, sampled from /proc/stat over a short window
  # (same idea as `top`: two snapshots, diff the idle/total ticks).
  cpuScript = pkgs.writeShellScript "waybar-cpu" ''
    ${barFn}
    read -r _ u1 n1 s1 i1 _ < /proc/stat
    sleep 0.3
    read -r _ u2 n2 s2 i2 _ < /proc/stat
    total=$(( (u2+n2+s2+i2) - (u1+n1+s1+i1) ))
    idle=$(( i2 - i1 ))
    pct=0
    (( total > 0 )) && pct=$(( 100 * (total-idle) / total ))
    bar="$(render_bar "$pct")"
    echo "{\"text\":\" $bar $pct%\",\"tooltip\":\"CPU: $pct%\"}"
  '';

  # RAM usage as a block bar, from /proc/meminfo.
  memoryScript = pkgs.writeShellScript "waybar-memory" ''
    ${barFn}
    total=$(awk '/MemTotal/ { print $2 }' /proc/meminfo)
    avail=$(awk '/MemAvailable/ { print $2 }' /proc/meminfo)
    pct=0
    (( total > 0 )) && pct=$(( 100 * (total-avail) / total ))
    bar="$(render_bar "$pct")"
    echo "{\"text\":\" $bar $pct%\",\"tooltip\":\"RAM: $pct% used\"}"
  '';

  # Output volume as a block bar (PipeWire via wpctl). Mute/scroll are wired
  # directly in the module config below since they're safe, expected actions.
  volumeScript = pkgs.writeShellScript "waybar-volume" ''
    ${barFn}
    raw="$(wpctl get-volume @DEFAULT_AUDIO_SINK@)"
    pct=$(awk '{ printf "%d", $2 * 100 }' <<< "$raw")
    if grep -q MUTED <<< "$raw"; then
      bar="$(render_bar 0)"
      echo "{\"text\":\" $bar muted\",\"class\":\"muted\",\"tooltip\":\"Volume: muted\"}"
    else
      icon=""
      (( pct < 50 )) && icon=""
      bar="$(render_bar "$pct")"
      echo "{\"text\":\"$icon $bar $pct%\",\"class\":\"normal\",\"tooltip\":\"Volume: $pct%\"}"
    fi
  '';

  # Microphone mute status (PipeWire/PulseAudio via pactl). Toggle wired
  # directly in the module config below.
  micScript = pkgs.writeShellScript "waybar-mic" ''
    if pactl get-source-mute @DEFAULT_SOURCE@ | grep -q yes; then
      echo '{"text":"","class":"muted","tooltip":"Microphone: muted"}'
    else
      echo '{"text":"","class":"normal","tooltip":"Microphone: unmuted"}'
    fi
  '';
in {
  programs.waybar = {
    enable = true;
    systemd.enable = true;

    settings.mainBar = {
      layer = "top";
      inherit position;
      height = 34;
      margin-top = if position == "top" then gaps-in * 2 else 0;
			margin-bottom = if position == "top" then 0 else gaps-in * 2;
      margin-left = gaps-out;
      margin-right = gaps-out;

      modules-left = [ "clock" "network" "bluetooth" "custom/vpn" ];
      modules-center = [ "hyprland/workspaces" ];
      modules-right = [
        "custom/cpu"
        "custom/memory"
        "custom/weather"
        "tray"
        "custom/microphone"
        "custom/volume"
      ];

      clock = {
        format = "[ {:%I:%M %p} ]";
        format-alt = "  {:%a, %d %b %Y}";
        tooltip-format = "{calendar}";
      };

      network = {
        format-wifi = "{icon} ";
				format-icons = {
						enabled = "󰖩";
						disabled = "󰖪";
					};
        format-ethernet = "";
        format-disconnected = "";
        tooltip-format-wifi = "{essid}\n⇣{bandwidthDownBytes}  ⇡{bandwidthUpBytes}";
        tooltip-format-ethernet = "{ifname}\n⇣{bandwidthDownBytes}  ⇡{bandwidthUpBytes}";
      };

      bluetooth = {
        format = "{icon}";
        format-icons = {
          enabled = "";
          disabled = "󰂲";
        };
        tooltip-format = "Bluetooth is {status}";
      };

      "custom/vpn" = {
        exec = "${vpnScript}";
        return-type = "json";
        interval = 5;
        tooltip = false;
      };

      "hyprland/workspaces".format = "{icon}";

      "custom/cpu" = {
        exec = "${cpuScript}";
        return-type = "json";
        interval = 2;
        tooltip = true;
      };

      "custom/memory" = {
        exec = "${memoryScript}";
        return-type = "json";
        interval = 5;
        tooltip = true;
      };

      "custom/weather" = {
        exec = "${weatherScript}";
        interval = 1800;
        tooltip = false;
      };

      "custom/microphone" = {
        exec = "${micScript}";
        return-type = "json";
        interval = 1;
        on-click = "pactl set-source-mute @DEFAULT_SOURCE@ toggle";
        tooltip = true;
      };

      "custom/volume" = {
        exec = "${volumeScript}";
        return-type = "json";
        interval = 1;
        on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        on-scroll-up = "wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+";
        on-scroll-down = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        tooltip = true;
      };
    };

    style = ''
      @import "colors.css";

      * {
        font-family: "JetBrainsMono Nerd Font";
        font-size: 14px;
      }

      window#waybar {
        background: @background;
        color: @foreground;
      }

      /* === Bordered pill look, shared by every module container === */
      #clock,
      #network,
      #bluetooth,
      #custom-vpn,
      #custom-cpu,
      #custom-memory,
      #custom-weather,
      #tray,
      #custom-microphone,
      #custom-volume {
        padding: 6px 12px;
        margin: 6px 6px;
        background-color: @hover;
        border: 2px solid @border;
        border-radius: 4px;
        color: @foreground;
      }

      /* === Workspaces === */
      #workspaces {
        background-color: transparent;
        padding-left: 8px;
      }

      #workspaces button {
        all: initial;
        min-width: 0;
        padding: 6px 6px;
        margin: 6px 3px;
        border-radius: 4px;
        background-color: @hover;
        color: @foreground;
      }

      #workspaces button.active {
        color: @background;
        background-color: @accent;
      }

      /* === Status colors (connected/muted/disconnected states) === */
      #custom-vpn.disconnected,
      #network.disconnected,
      #custom-volume.muted,
      #custom-microphone.muted {
        border-color: @warn;
        color: @warn;
      }

      #custom-vpn.connected {
        border-color: @accent;
        color: @accent;
      }

      /* === Tooltips === */
      tooltip {
        background-color: @background;
        border: 1px solid @border;
        color: @foreground;
      }
    '';
  };
}
