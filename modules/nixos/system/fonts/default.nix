{ pkgs, inputs, ... }:
let
  googlesans-code-nerd = pkgs.stdenvNoCC.mkDerivation {
    pname = "googlesans-code-nerd";
    version = pkgs.googlesans-code.version;

    nativeBuildInputs = [
      pkgs.nerd-font-patcher
      pkgs.python3Packages.fonttools
    ];

    src = pkgs.googlesans-code;

    buildPhase = ''
      runHook preBuild
      mkdir -p out
      nerd-font-patcher \
        --complete \
        --quiet \
        --no-progressbars \
        --outputdir out \
        "$src/share/fonts/googlesans-code/GoogleSansCode[wght].ttf"

      python3 - <<'PY'
from fontTools.ttLib import TTFont
import glob, os
family = "GoogleSansCode Nerd Font"
for path in glob.glob("out/*.ttf"):
    font = TTFont(path)
    style = "Regular"
    for r in font["name"].names:
        if r.nameID == 2:
            try:
                style = r.toUnicode()
            except Exception:
                pass
            break
    for record in font["name"].names:
        if record.nameID not in (1, 3, 4, 16):
            continue
        enc = "utf-16-be" if record.platformID == 3 else "latin-1"
        if record.nameID in (1, 16):
            record.string = family.encode(enc)
        elif record.nameID == 4:
            record.string = f"{family} {style}".encode(enc)
        elif record.nameID == 3:
            record.string = f"{family}-{style}".encode(enc)
    out = "out/GoogleSansCodeNerdFont-Regular.ttf"
    font.save(out)
    if os.path.abspath(path) != os.path.abspath(out):
        os.remove(path)
PY
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/fonts/truetype
      cp out/*.ttf $out/share/fonts/truetype/
      runHook postInstall
    '';
  };
in
{
  fonts = {
    packages = with pkgs; [
      noto-fonts-color-emoji
      nerd-fonts.fira-code
      nerd-fonts.jetbrains-mono
      nerd-fonts.gohufont
      googlesans-code-nerd
      inputs.apple-fonts.packages.${pkgs.system}.sf-pro-nerd
    ];

    enableDefaultPackages = false;

    fontconfig = {
      defaultFonts = {
        monospace = [
          "GoogleSansCode Nerd Font"
          "Noto Color Emoji"
        ];
        serif = [
          "GoogleSansCode Nerd Font"
          "Noto Color Emoji"
        ];
        sansSerif = [
          "GoogleSansCode Nerd Font"
          "Noto Color Emoji"
        ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };
}
