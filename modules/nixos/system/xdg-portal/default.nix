{ pkgs, ... }: {
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = false;
    # Prefer Hyprland's portal for ScreenCast. xdg-desktop-portal-wlr
    # conflicts with it and can leave Discord with an empty share picker.
    wlr.enable = false;
    extraPortals = [
      pkgs.xdg-desktop-portal-hyprland
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      common.default = [ "hyprland" "gtk" ];
      hyprland.default = [ "hyprland" "gtk" ];
    };
  };
}
