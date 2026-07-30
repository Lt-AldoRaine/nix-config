{ config, pkgs, ... }:
let
  inherit (config.var.theme.bar) position;
  inherit (config.var.theme) gaps-in;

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

  weatherScript = pkgs.writeShellScript "waybar-weather" ''
    curl -s 'https://wttr.in/?format=%c+%t' || echo "N/A"
  '';

  vpnScript = pkgs.writeShellScript "waybar-mullvad" ''
    status="$(mullvad status -j 2>/dev/null)"
    state="$(echo "$status" | ${pkgs.jq}/bin/jq -r '.state // "disconnected"')"
    case "$state" in
      connected)
        loc="$(echo "$status" | ${pkgs.jq}/bin/jq -r '.details.location | "\(.city), \(.country)"')"
        echo "{\"text\":\" $loc\",\"tooltip\":\"Connected via $loc\",\"class\":\"connected\"}" ;;
      connecting|disconnecting)
        echo "{\"text\":\" $state\",\"class\":\"connecting\"}" ;;
      *)
        echo '{"text":" Disconnected","class":"disconnected"}' ;;
    esac
  '';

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
in
{
  programs.waybar = {
    enable = true;
    systemd.enable = true;

    settings.mainBar = {
      layer = "top";
      inherit position;
      height = 34;
      margin-top = 0;
      margin-bottom = 0;
      margin-left = gaps-in;
      margin-right = gaps-in;

      modules-left = [
        "clock"
        "network"
        "bluetooth"
        "custom/vpn"
      ];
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
				format-ethernet = "{icon}";
				format-disconnected = "{icon}";
				format-icons = {
					enabled = "󰖩";
					disabled = "󰖪";
				};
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
        tooltip = true;
      };

      "hyprland/workspaces" = {
        format = "{icon}";
        persistent-workspaces = {
          "*" = [ 1 2 3 4 5 ];
        };
        on-click = "activate";
      };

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
              background: transparent;
              color: @on_background;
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
              background-color: @background;
              border: 2px solid @primary;
              border-radius: 4px;
              color: @on_background;
            }

            /* === Workspaces === */
            #workspaces {
              background-color: @background;
              padding-left: 8px;
              border-radius: 4px;
              margin: 6px 6px;
              border: 2px solid @primary;
            }

            #workspaces button {
              all: initial;
              min-width: 24px;
              min-height: 24px;
              padding: 0;
              margin: 6px 1px;
              border-radius: 0;
              background-color: @background;
              color: @on_background;
              font-weight: bold;
            }

            #workspaces button.active {
              color: @on_primary;
              background-color: @primary;
            }

            /* === Status colors (connected/muted/disconnected states) === */
            #custom-vpn.disconnected,
            #network.disconnected,
            #custom-volume.muted,
            #custom-microphone.muted {
              border-color: @error;
              color: @error;
            }

            #custom-vpn.connected {
              border-color: @secondary;
              color: @secondary;
            }

            /* === Tooltips === */
            tooltip {
              background-color: @background;
              border: 1px solid @primary;
              color: @on_background;
            }
    '';
  };
}
