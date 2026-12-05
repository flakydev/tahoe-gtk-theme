#!/usr/bin/env bash
# Nix-native build of the MacTahoe GTK theme.
# Only GTK 2/3/4, Light and Dark, default accent. No GNOME Shell, Cinnamon,
# XFWM, Metacity, Plank, Unity, GDM, Firefox, Flatpak or other tweaks.
set -euo pipefail

: "${SRC:?}"
: "${out:?}"

work="$TMPDIR/mactahoe-gtk-theme"
rm -rf "$work"
cp -a "$SRC" "$work"
chmod -R u+w "$work"

src="$work/src"
theme_root="$out/share/themes"
mkdir -p "$theme_root"

# The upstream SCSS imports these generated files. The defaults are exactly
# what we want: default accent, standard scheme, normal opacity, normal alt,
# compact/laptop metrics and no blur/darker overrides.
cp "$src/sass/_theme-options.scss" "$src/sass/_theme-options-temp.scss"
cp "$src/sass/_gtk-base.scss" "$src/sass/_gtk-base-temp.scss"

install_theme() {
  local color="$1"
  local c icon_color target

  c="-$color"

  if [[ "$color" == "Dark" ]]; then
    icon_color="-dark"
  else
    icon_color="-light"
  fi

  target="$theme_root/MacTahoe$c"

  mkdir -p "$target/gtk-2.0" "$target/gtk-3.0" "$target/gtk-4.0"

  cat > "$target/index.theme" <<EOF
[Desktop Entry]
Type=X-GNOME-Metatheme
Name=MacTahoe$c
Comment=A MacOS Tahoe like Gtk+ theme based on Elegant Design
Encoding=UTF-8

[X-GNOME-Metatheme]
GtkTheme=MacTahoe$c
IconTheme=MacTahoe$icon_color
ButtonLayout=close,minimize,maximize:menu
EOF

  # GTK 3
  cp -a "$src/assets/gtk/thumbnails/thumbnail$c.png" \
    "$target/gtk-3.0/thumbnail.png"
  cp -a "$src/assets/gtk/common-assets/assets" "$target/gtk-3.0/"
  cp -a "$src/assets/gtk/scalable" "$target/gtk-3.0/assets"
  cp -a "$src/assets/gtk/windows-assets/titlebutton" \
    "$target/gtk-3.0/windows-assets"
  sassc -t expanded "$src/main/gtk-3.0/gtk$c.scss" \
    "$target/gtk-3.0/gtk.css"
  sassc -t expanded "$src/main/gtk-3.0/gtk-Dark.scss" \
    "$target/gtk-3.0/gtk-dark.css"

  # GTK 4
  cp -a "$src/assets/gtk/thumbnails/thumbnail$c.png" \
    "$target/gtk-4.0/thumbnail.png"
  cp -a "$src/assets/gtk/common-assets/assets" "$target/gtk-4.0/"
  cp -a "$src/assets/gtk/scalable" "$target/gtk-4.0/assets"
  cp -a "$src/assets/gtk/windows-assets/titlebutton" \
    "$target/gtk-4.0/windows-assets"
  sassc -t expanded "$src/main/gtk-4.0/gtk$c.scss" \
    "$target/gtk-4.0/gtk.css"
  sassc -t expanded "$src/main/gtk-4.0/gtk-Dark.scss" \
    "$target/gtk-4.0/gtk-dark.css"

  # GTK 2
  cp -a "$src/main/gtk-2.0/gtkrc$c" "$target/gtk-2.0/gtkrc"
  cp -a "$src/main/gtk-2.0/menubar-toolbar$c.rc" \
    "$target/gtk-2.0/menubar-toolbar.rc"
  cp -a "$src/main/gtk-2.0/common/"*.rc "$target/gtk-2.0/"
  cp -a "$src/assets/gtk-2.0/assets-common$c" "$target/gtk-2.0/assets"
  cp -a "$src/assets/gtk-2.0/assets$c/"*.png "$target/gtk-2.0/assets/"
}

install_theme Light
install_theme Dark
