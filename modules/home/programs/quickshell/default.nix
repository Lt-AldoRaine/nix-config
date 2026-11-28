{ ... }: {
  programs.quickshell = {
    enable = true;
    # Started from Hyprland's hyprland.start hook. The systemd unit never
    # runs under LightDM because graphical-session.target is not reached.
    systemd.enable = false;
  };
}
