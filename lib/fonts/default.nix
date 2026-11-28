{ lib }:
{
  mkGoogleSansCodeNerd = pkgs: import ./googlesans-code-nerd.nix { inherit pkgs; };

  # Explicit family fallbacks matter for Qt/quickshell, which often requests
  # "GoogleSansCode Nerd Font" directly instead of sans-serif/monospace.
  # Noto covers general Unicode; Symbols covers Nerd Font PUA gaps; emoji last.
  nerdSymbolFallbacks = ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <alias binding="weak">
        <family>sans-serif</family>
        <prefer>
          <family>GoogleSansCode Nerd Font</family>
          <family>Symbols Nerd Font</family>
          <family>Noto Sans</family>
          <family>Noto Sans CJK JP</family>
          <family>Noto Color Emoji</family>
        </prefer>
      </alias>

      <alias binding="weak">
        <family>serif</family>
        <prefer>
          <family>GoogleSansCode Nerd Font</family>
          <family>Symbols Nerd Font</family>
          <family>Noto Serif</family>
          <family>Noto Sans CJK JP</family>
          <family>Noto Color Emoji</family>
        </prefer>
      </alias>

      <alias binding="weak">
        <family>monospace</family>
        <prefer>
          <family>GoogleSansCode Nerd Font</family>
          <family>Symbols Nerd Font Mono</family>
          <family>Noto Sans Mono</family>
          <family>Noto Sans CJK JP</family>
          <family>Noto Color Emoji</family>
        </prefer>
      </alias>

      <match target="pattern">
        <test qual="any" name="family"><string>GoogleSansCode Nerd Font</string></test>
        <edit name="family" mode="append" binding="weak">
          <family>Symbols Nerd Font</family>
          <family>Noto Sans</family>
          <family>Noto Sans Mono</family>
          <family>Noto Sans CJK JP</family>
          <family>Noto Color Emoji</family>
        </edit>
      </match>

      <match target="pattern">
        <test qual="any" name="family"><string>FiraCode Nerd Font Mono</string></test>
        <edit name="family" mode="append" binding="weak">
          <family>Symbols Nerd Font Mono</family>
          <family>Noto Sans Mono</family>
          <family>Noto Color Emoji</family>
        </edit>
      </match>

      <match target="pattern">
        <test qual="any" name="family"><string>FiraCode Nerd Font Propo</string></test>
        <edit name="family" mode="append" binding="weak">
          <family>Symbols Nerd Font</family>
          <family>Noto Sans</family>
          <family>Noto Color Emoji</family>
        </edit>
      </match>

      <match target="pattern">
        <test qual="any" name="family"><string>JetBrainsMono Nerd Font</string></test>
        <edit name="family" mode="append" binding="weak">
          <family>Symbols Nerd Font Mono</family>
          <family>Noto Sans Mono</family>
          <family>Noto Color Emoji</family>
        </edit>
      </match>

      <match target="pattern">
        <test qual="any" name="family"><string>SFProDisplay Nerd Font</string></test>
        <edit name="family" mode="append" binding="weak">
          <family>Symbols Nerd Font</family>
          <family>Noto Sans</family>
          <family>Noto Color Emoji</family>
        </edit>
      </match>

      <match target="pattern">
        <test qual="any" name="family"><string>SF Pro Display Nerd Font</string></test>
        <edit name="family" mode="append" binding="weak">
          <family>Symbols Nerd Font</family>
          <family>Noto Sans</family>
          <family>Noto Color Emoji</family>
        </edit>
      </match>

      <match target="pattern">
        <test qual="any" name="family"><string>SFPro Nerd Font</string></test>
        <edit name="family" mode="append" binding="weak">
          <family>Symbols Nerd Font</family>
          <family>Noto Sans</family>
          <family>Noto Color Emoji</family>
        </edit>
      </match>
    </fontconfig>
  '';
}
