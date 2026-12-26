{
  lib,
  stdenvNoCC,
  fetchurl,
  p7zip,
}:
let
  # The URLs carry no version, so a hash stops matching when Apple updates that image.
  images = {
    NY = "sha256-HC7ttFJswPMm+Lfql49aQzdWR2osjFYHJTdgjtuI+PQ=";
    SF-Arabic = "sha256-J2DGLVArdwEsSVF8LqOS7C1MZH/gYJhckn30jRBRl7k=";
    SF-Armenian = "sha256-/9cVrpPXwhW+P0NLhGJBhHebtQsrs9Zrj9QogMZfra0=";
    SF-Compact = "sha256-R2AE8EJpRIDKRlar5JNrJ1mOPVhCYViiCWGSeiIRutI=";
    SF-Georgian = "sha256-wWsXmEcrJiMkRTMepRrIKZJgZ0/o+386NU7t61OQotI=";
    SF-Hebrew = "sha256-MljkBxW4vPRelEHbv3IYruqlcAZdzB97+lXJ7W0Lk4Q=";
    SF-Mono = "sha256-bUoLeOOqzQb5E/ZCzq0cfbSvNO1IhW1xcaLgtV2aeUU=";
    SF-Pro = "sha256-W5FliCV8KIw7PISpE96NUmipbppqCYofjZFgQodGBcY=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "apple-fonts";
  # The date of the newest image.
  version = "0-2026-12-15";

  srcs = lib.mapAttrsToList (
    name: hash:
    fetchurl {
      url = "https://devimages-cdn.apple.com/design/resources/download/${name}.dmg";
      inherit hash;
    }
  ) images;

  sourceRoot = ".";

  nativeBuildInputs = [ p7zip ];

  # Each image holds an installer package, whose payload is a cpio archive with the fonts. 7z opens
  # some images straight to the payload, and others only to the package.
  unpackCmd = ''
    dir=$(basename "$(stripHash "$curSrc")" .dmg)
    7z x "$curSrc" -o"$dir" >/dev/null
    if [ ! -e "$dir/Payload~" ]; then
      7z x "$dir"/*/*.pkg -o"$dir" >/dev/null
    fi
    7z x -tcpio "$dir/Payload~" -o"$dir" './Library/Fonts/*' >/dev/null
    rm "$dir/Payload~"
  '';

  installPhase = ''
    runHook preInstall

    for dir in ${toString (lib.attrNames images)}; do
      fonts=("$dir"/Library/Fonts/*.[ot]tf)
      [ -e "''${fonts[0]}" ] || { echo "no fonts in $dir.dmg" >&2; exit 1; }
    done
    install -Dm444 -t $out/share/fonts/opentype */Library/Fonts/*.otf
    install -Dm444 -t $out/share/fonts/truetype */Library/Fonts/*.ttf

    runHook postInstall
  '';

  dontFixup = true;

  outputHashMode = "recursive";
  outputHash = "sha256-SAl6McXkTqTDtJt/EaHE5ALMZuN5lsjw6pwumSTL4yM=";

  # The license forbids redistribution. Keep the fonts out of binary caches: ci.nix does not cache
  # local builds.
  preferLocalBuild = true;

  meta = {
    description = "Apple's San Francisco and New York font families";
    homepage = "https://developer.apple.com/fonts/";
    license = lib.licenses.unfree;
    maintainers = [ lib.maintainers.kugland ];
    platforms = lib.platforms.all;
  };
}
