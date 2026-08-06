{ lib, ... }: {
  programs.quickshell = {
    enable = true;
    systemd.enable = true;
    systemd.target = "graphical-session.target";
  };

  # Bind as soon as Hyprland is up (UWSM); do not wait for the full session.
  systemd.user.services.quickshell = {
    Unit.After = lib.mkForce [
      "wayland-wm@hyprland.desktop.service"
    ];
  };
}
