{ pkgs, ... }: {
  home.packages = [ pkgs.adw-gtk3 ];

  home.sessionVariables.GTK_THEME = "adw-gtk3-dark";

  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    cursorTheme = {
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 24;
    };
    font = {
      name = "GoogleSansCode Nerd Font";
      size = 14;
    };
    gtk3 = {
      extraConfig.gtk-application-prefer-dark-theme = 1;
      extraCss = ''
        @import url("colors.css");
      '';
    };
    gtk4 = {
      extraConfig.gtk-application-prefer-dark-theme = 1;
      extraCss = ''
        @import url("colors.css");
      '';
    };
  };

  # Prefer dark variant for libadwaita / GTK4 apps.
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
}
