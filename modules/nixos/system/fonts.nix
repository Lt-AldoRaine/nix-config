{ pkgs, fonts, inputs, ... }:
let
  googlesans-code-nerd = fonts.mkGoogleSansCodeNerd pkgs;
in
{
  fonts = {
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      nerd-fonts.fira-code
      nerd-fonts.symbols-only
      nerd-fonts.jetbrains-mono
      nerd-fonts.gohufont
      googlesans-code-nerd
      inputs.apple-fonts.packages.${pkgs.system}.sf-pro-nerd
    ];

    # Keep this false so we control the set explicitly above. The important
    # Unicode coverage comes from noto-fonts / noto-fonts-cjk-sans.
    enableDefaultPackages = false;

    fontconfig = {
      useEmbeddedBitmaps = true;

      defaultFonts = {
        monospace = [
          "GoogleSansCode Nerd Font"
          "Symbols Nerd Font Mono"
          "Noto Sans Mono"
          "Noto Sans CJK JP"
          "Noto Color Emoji"
        ];
        serif = [
          "GoogleSansCode Nerd Font"
          "Symbols Nerd Font"
          "Noto Serif"
          "Noto Sans CJK JP"
          "Noto Color Emoji"
        ];
        sansSerif = [
          "GoogleSansCode Nerd Font"
          "Symbols Nerd Font"
          "Noto Sans"
          "Noto Sans CJK JP"
          "Noto Color Emoji"
        ];
        emoji = [ "Noto Color Emoji" ];
      };

      localConf = fonts.nerdSymbolFallbacks;
    };
  };
}
