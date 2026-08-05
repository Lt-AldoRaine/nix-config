# sourced from https://github.com/anotherhadi/nixy/blob/main/nixos/tuigreet.nix

{ pkgs, ... }: {
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command =
          "${pkgs.tuigreet}/bin/tuigreet --remember --asterisks --container-padding 2 --time --time-format '%I:%M %p | %a • %h | %F' --cmd Hyprland";
        user = "greeter";
      };
    };
  };

  environment.systemPackages = with pkgs; [ tuigreet ];

  # services.xserver.enable (needed elsewhere for keyboard layout) pulls in
  # lightdm by default when no display manager is picked, which fights
  # greetd for the display-manager.service unit and hides the tuigreet
  # prompt on boot.
  services.xserver.displayManager.lightdm.enable = false;

  # this is a life saver.
  # literally no documentation about this anywhere.
  # might be good to write about this...
  # https://www.reddit.com/r/NixOS/comments/u0cdpi/tuigreet_with_xmonad_how/
  systemd.services.greetd.serviceConfig = {
    Type = "idle";
    StandardInput = "tty";
    StandardOutput = "tty";
    StandardError = "journal"; # Without this errors will spam on screen
    # Without these bootlogs will spam on screen
    TTYReset = true;
    TTYVHangup = true;
    TTYVTDisallocate = true;
  };


}
