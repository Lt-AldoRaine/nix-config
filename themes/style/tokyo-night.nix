{ pkgs, fonts, ... }:
let
  googlesans-code-nerd = fonts.mkGoogleSansCodeNerd pkgs;
in
{
  stylix = {
    enable = true;

    base16Scheme = "${pkgs.base16-schemes}/share/themes/tokyo-night-dark.yaml";

    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
      size = 24;
    };

    fonts = {
      monospace = {
        package = googlesans-code-nerd;
        name = "GoogleSansCode Nerd Font";
      };
      sansSerif = {
        package = googlesans-code-nerd;
        name = "GoogleSansCode Nerd Font";
      };
      serif = {
        package = googlesans-code-nerd;
        name = "GoogleSansCode Nerd Font";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
      sizes = {
        applications = 14;
        desktop = 14;
        popups = 14;
        terminal = 14;
      };

    };

    targets.nixvim = {
      enable = true;
      plugin = "base-16-nvim";
      transparentBackground = {
        main = true;
        signColumn = true;
      };

    };

    polarity = "dark";
  };

}
