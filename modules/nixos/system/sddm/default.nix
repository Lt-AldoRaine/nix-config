{ pkgs, ... }:
{
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    package = pkgs.kdePackages.sddm; # Qt6 build required for Qylock's Qt6 themes
  };

  # programs.qylock = {
  #   enable = true;
  #   theme = "enfield";
  # };
}
