{ pkgs, ... }:
let
  qt5Dark = "${pkgs.libsForQt5.qt5ct}/share/qt5ct/colors/darker.conf";
  qt6Dark = "${pkgs.qt6Packages.qt6ct}/share/qt6ct/colors/darker.conf";
in
{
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

  # Breeze picks its palette from kdeglobals outside Plasma.
  xdg.configFile."kdeglobals".text = ''
    [General]
    ColorScheme=BreezeDark
  '';

  xdg.configFile."qt5ct/qt5ct.conf".text = ''
    [Appearance]
    color_scheme_path=${qt5Dark}
    custom_palette=true
    standard_dialogs=default
    style=Breeze

    [Fonts]
    fixed="GoogleSansCode Nerd Font,14"
    general="GoogleSansCode Nerd Font,14"
  '';

  xdg.configFile."qt6ct/qt6ct.conf".text = ''
    [Appearance]
    color_scheme_path=${qt6Dark}
    custom_palette=true
    standard_dialogs=default
    style=Breeze

    [Fonts]
    fixed="GoogleSansCode Nerd Font,14"
    general="GoogleSansCode Nerd Font,14"
  '';
}
