{
  lib,
  stdenv,
  sassc,
  src,
  gnomeShellVersion ? "48",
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
    export THEME_GNOME_SHELL_VERSION="${toString gnomeShellVersion}"

    bash ${./build-gtk-theme.sh}

    runHook postInstall
  '';

  meta = {
    description = "MacTahoe GTK and GNOME Shell theme for Linux desktops";
    homepage = "https://github.com/vinceliuice/MacTahoe-gtk-theme";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
