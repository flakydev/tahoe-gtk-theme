{
  lib,
  stdenv,
  src,
}:

stdenv.mkDerivation {
  pname = "mactahoe-icon-theme";
  version = "unstable";

  inherit src;

  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    export SRC="${src}"

    bash ${./build-icon-theme.sh}

    runHook postInstall
  '';

  meta = {
    description = "MacTahoe icon theme with bold panel icons for Linux desktops";
    homepage = "https://github.com/vinceliuice/MacTahoe-icon-theme";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux;
  };
}
