{ pkgs }:
pkgs.stdenvNoCC.mkDerivation {
  pname = "googlesans-code-nerd";
  version = pkgs.googlesans-code.version;

  nativeBuildInputs = [
    pkgs.nerd-font-patcher
    pkgs.python3Packages.fonttools
  ];

  src = pkgs.googlesans-code;

  buildPhase = ''
    runHook preBuild
    mkdir -p static out

    # fontforge cannot patch variable fonts reliably. Instantiate the
    # published static weights first, then run the nerd font patcher.
    python3 - <<PY
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

src = "$src/share/fonts/googlesans-code/GoogleSansCode[wght].ttf"
vf = TTFont(src)

# Keep MONO=1 to match upstream's coded/static instances.
weights = [
    ("Light", 300),
    ("Regular", 400),
    ("Medium", 500),
    ("SemiBold", 600),
    ("Bold", 700),
]

for style, wght in weights:
    font = instantiateVariableFont(vf, {"wght": wght, "MONO": 1}, inplace=False)
    # Force style metadata before patching so outputs stay distinct.
    for record in font["name"].names:
        if record.nameID not in (2, 4, 6, 17):
            continue
        enc = "utf-16-be" if record.platformID == 3 else "latin-1"
        if record.nameID in (2, 17):
            record.string = style.encode(enc)
        elif record.nameID == 4:
            record.string = f"Google Sans Code {style}".encode(enc)
        elif record.nameID == 6:
            record.string = f"GoogleSansCode-{style}".encode("latin-1" if record.platformID != 3 else enc)
    if "OS/2" in font:
        font["OS/2"].usWeightClass = wght
    path = f"static/GoogleSansCode-{style}.ttf"
    font.save(path)
    print(f"instantiated {path}")
PY

    # Patch each weight into its own directory so the patcher cannot
    # clobber earlier outputs that share a generated filename.
    for style in Light Regular Medium SemiBold Bold; do
      mkdir -p "patched/$style"
      nerd-font-patcher \
        --complete \
        --careful \
        --quiet \
        --no-progressbars \
        --outputdir "patched/$style" \
        "static/GoogleSansCode-$style.ttf"

      python3 - <<PY
from fontTools.ttLib import TTFont
import glob
import os
import sys

style = "$style"
family = "GoogleSansCode Nerd Font"
weight_map = {
    "Light": 300,
    "Regular": 400,
    "Medium": 500,
    "SemiBold": 600,
    "Bold": 700,
}

paths = glob.glob(f"patched/{style}/*.ttf")
if not paths:
    sys.exit(f"no patched font produced for {style}")
path = paths[0]
font = TTFont(path)

for record in font["name"].names:
    if record.nameID not in (1, 2, 3, 4, 6, 16, 17):
        continue
    enc = "utf-16-be" if record.platformID == 3 else "latin-1"
    if record.nameID in (1, 16):
        record.string = family.encode(enc)
    elif record.nameID in (2, 17):
        record.string = style.encode(enc)
    elif record.nameID == 4:
        record.string = f"{family} {style}".encode(enc)
    elif record.nameID == 3:
        record.string = f"{family}-{style}".encode(enc)
    elif record.nameID == 6:
        ps = f"GoogleSansCodeNF-{style}"
        record.string = ps.encode("latin-1" if record.platformID != 3 else enc)

if "OS/2" in font:
    font["OS/2"].usWeightClass = weight_map[style]

out = f"out/GoogleSansCodeNerdFont-{style}.ttf"
font.save(out)
print(f"saved {out}")
PY
    done
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/fonts/truetype
    cp out/*.ttf $out/share/fonts/truetype/
    runHook postInstall
  '';
}
