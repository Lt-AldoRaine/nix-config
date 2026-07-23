{ lib, config, ... }: {
  # Kitty uses its own font instead of Stylix's global monospace font.
  # Colors are unaffected either way - they come from wallust's
  # colors.conf, included last below, which always wins.
  stylix.targets.kitty.enable = false;

  programs.kitty = lib.mkMerge [
    {
      enable = lib.mkDefault true;
      font = {
        name = "GohuFont 11 Nerd Font Mono";
        size = 16;
      };
    }
    {
      extraConfig = "include colors.conf";
      settings = {
        scrollback_lines = 10000;
        initial_window_width = 1200;
        initial_window_height = 600;
        update_check_interval = 0;
        enable_audio_bell = false;
        confirm_os_window_close = "0";
        remember_window_size = "no";
        disable_ligatures = "never";
        url_style = "curly";
        cursor_shape = "Underline";
        cursor_underline_thickness = 3;
        window_padding_width = 10;
      };
    }
  ];

  gtk = {
    enable = lib.mkDefault true;
    gtk3.extraCss = ''
      @import url("file://${config.home.homeDirectory}/.config/gtk-3.0/colors.css");
    '';
    gtk4.extraCss = ''
      @import url("file://${config.home.homeDirectory}/.config/gtk-4.0/colors.css");
    '';
  };
}
