{ config, pkgs, ... }: {
  imports = [
    ./variables.nix

    # system
    ../../../modules/home/system/wofi
    # ../../../modules/home/system/waybar
    ../../../modules/home/system/hyprland
    ../../../modules/home/system/awww
    ../../../modules/home/system/matugen
    ../../../modules/home/system/cursor
    ../../../modules/home/system/gtk
    ../../../modules/home/system/qt
    # ../../../modules/home/system/waypaper

    # programs
    ../../../modules/home/programs/git
    ../../../modules/home/programs/kitty
    ../../../modules/home/programs/shell
    ../../../modules/home/programs/nvim
    ../../../modules/home/programs/thunar
    ../../../modules/home/programs/spicetify
    ../../../modules/home/programs/quickshell
    ../../../modules/home/programs/easyeffects
  ];

  home = {
    inherit (config.var) username;
    homeDirectory = "/home/" + config.var.username;

    packages = with pkgs; [
      discord
      fastfetch
      scarlett2

      runelite
      bolt-launcher
      polymc

      go
      git
      nodejs
      python3
			cursor-cli
      code-cursor

      libation
      zip
      unzip
      optipng
      pfetch
      pandoc
      ripgrep
      firefox
      playerctl
			quickshell
    ];
    stateVersion = "26.05";
  };

  #enable home-manager programs
  programs.home-manager.enable = true;

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";
}
