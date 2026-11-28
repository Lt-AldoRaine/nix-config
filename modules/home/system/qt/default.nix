{ pkgs, ... }: {
  home.packages = with pkgs; [
    libsForQt5.qt5ct
    qt6Packages.qt6ct
    kdePackages.breeze
  ];

  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style.name = "breeze";
  };

  xdg.configFile."qt5ct/qt5ct.conf".text = ''
    [Appearance]
    custom_palette=false
    standard_dialogs=default
    style=Breeze

    [Fonts]
    fixed="GoogleSansCode Nerd Font,14"
    general="GoogleSansCode Nerd Font,14"
  '';

  xdg.configFile."qt6ct/qt6ct.conf".text = ''
    [Appearance]
    custom_palette=false
    standard_dialogs=default
    style=Breeze

    [Fonts]
    fixed="GoogleSansCode Nerd Font,14"
    general="GoogleSansCode Nerd Font,14"
  '';
}
