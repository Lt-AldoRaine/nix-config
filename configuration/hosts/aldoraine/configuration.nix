{ config, pkgs, ... }: {
  imports = [
		#services
		../../../modules/nixos/services/audio/default.nix
		../../../modules/nixos/services/bluetooth/default.nix
		../../../modules/nixos/services/lanzaboote/default.nix

		#system
		../../../modules/nixos/system/nix/default.nix
		../../../modules/nixos/system/fonts/default.nix
		../../../modules/nixos/system/users/default.nix
		../../../modules/nixos/system/utils/default.nix
		../../../modules/nixos/system/timezone/default.nix
		../../../modules/nixos/system/home-manager/default.nix
		../../../modules/nixos/system/systemd-boot/default.nix
		../../../modules/nixos/system/network-manager/default.nix
    ../../../modules/nixos/system/xdg-portal/default.nix
		../../../modules/nixos/system/nvidia/default.nix
    ../../../modules/nixos/system/sddm/default.nix

    ../../../themes/style/tokyo-night.nix

    ./hardware-configuration.nix
    ./variables.nix
  ];

  home-manager.users."${config.var.username}" = import ./home.nix;
	programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  programs.ssh = {
    extraConfig = ''
      Host homelab
        Hostname 192.168.2.2
        Port 22 
        User connor
        IdentityFile ~/.ssh/computa
        SetEnv TERM=xterm-256color
    '';
  };

  system.stateVersion = "26.05";
}
