{
  lib,
  stdenv,
  sassc,
  src,
}:

stdenv.mkDerivation {
  pname = "mactahoe-gtk-theme";
  version = "unstable";

  inherit src;

  nativeBuildInputs = [ sassc ];

  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    export SRC="${src}"

    bash ${./build-gtk-theme.sh}

    runHook postInstall
  '';

  meta = {
    description = "MacTahoe GTK theme for Linux desktops";
    homepage = "https://github.com/vinceliuice/MacTahoe-gtk-theme";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
