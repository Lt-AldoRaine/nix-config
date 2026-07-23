# awww displays wallpapers; colors come from wallust at runtime.
# The daemon just holds whatever image was last set (via wallust's
# wallpaper-cycle script). ExecStartPost restores it after a crash-restart.
{ config, pkgs, ... }: {
  home.packages = [ pkgs.awww ];

  systemd.user.services.awww-daemon = {
    Unit = { Description = "awww wallpaper daemon"; };
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.awww}/bin/awww-daemon";
      # If the daemon crashes and gets restarted (see the "We failed to find
      # wayland buffer" issue upstream - more common with animated gifs),
      # it comes back up with nothing loaded. Reapply whatever was last
      # cached so the screen doesn't fall back to a flat background color.
      ExecStartPost = "-${pkgs.awww}/bin/awww restore";
      ExecStop = "${pkgs.awww}/bin/awww kill";
      Restart = "on-failure";
    };
    Install = { WantedBy = [ config.wayland.systemd.target ]; };
  };
}
