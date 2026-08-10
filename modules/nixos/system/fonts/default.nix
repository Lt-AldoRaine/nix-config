{ pkgs, fonts, inputs, ... }:
let
  googlesans-code-nerd = fonts.mkGoogleSansCodeNerd pkgs;
in
{
  fonts = {
    packages = with pkgs; [
      noto-fonts-color-emoji
      nerd-fonts.fira-code
      nerd-fonts.symbols-only
      nerd-fonts.jetbrains-mono
      nerd-fonts.gohufont
      googlesans-code-nerd
      inputs.apple-fonts.packages.${pkgs.system}.sf-pro-nerd
    ];

    enableDefaultPackages = false;

    fontconfig = {
      useEmbeddedBitmaps = true;

      defaultFonts = {
        monospace = [
          "GoogleSansCode Nerd Font"
          "Symbols Nerd Font Mono"
          "Noto Color Emoji"
        ];
        serif = [
          "GoogleSansCode Nerd Font"
          "Symbols Nerd Font"
          "Noto Color Emoji"
        ];
        sansSerif = [
          "GoogleSansCode Nerd Font"
          "Symbols Nerd Font"
          "Noto Color Emoji"
        ];
        emoji = [ "Noto Color Emoji" ];
      };

      localConf = fonts.nerdSymbolFallbacks;
    };
  };
}
