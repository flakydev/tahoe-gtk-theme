#!/usr/bin/env bash
# Nix-native build of the MacTahoe GTK and GNOME Shell themes.
# Only GTK 2/3/4 + GNOME Shell, Light and Dark, default accent.
# Cinnamon, XFWM, Metacity, Plank, Unity, GDM, Firefox, Flatpak and other
# installer tweaks are deliberately left out.
set -euo pipefail

: "${SRC:?}"
: "${out:?}"

gnome_shell_version="${THEME_GNOME_SHELL_VERSION:-48}"

case "$gnome_shell_version" in
  3.28*)
    shell_major=3
    shell_widgets=3-28
    shell_extensions=3-28
    ;;
  *)
    shell_major="${gnome_shell_version%%.*}"
    if ! [[ "$shell_major" =~ ^[0-9]+$ ]] || (( shell_major < 40 )); then
      echo "Unsupported THEME_GNOME_SHELL_VERSION: $gnome_shell_version" >&2
      exit 1
    fi

    if (( shell_major >= 48 )); then
      shell_widgets=48-0
    elif (( shell_major >= 47 )); then
      shell_widgets=47-0
    elif (( shell_major >= 46 )); then
      shell_widgets=46-0
    elif (( shell_major >= 44 )); then
      shell_widgets=44-0
    elif (( shell_major >= 42 )); then
      shell_widgets=42-0
    else
      shell_widgets=40-0
    fi

    if (( shell_major >= 46 )); then
      shell_extensions=46-0
    else
      shell_extensions=40-0
    fi
    ;;
esac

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

# GNOME 47+ changed a few shell widget details.
if (( shell_major >= 47 )); then
  sed -i "s/\$shell_version: 'old';/\$shell_version: 'new';/" \
    "$src/sass/_theme-options-temp.scss"
fi

# Select the right shell widget and extension bundle for the target version.
cp "$src/main/gnome-shell/_shell-base.scss" \
  "$src/main/gnome-shell/_shell-base-temp.scss"
sed -i "s/GNOME_SHELL: 46/GNOME_SHELL: ${shell_major}/" \
  "$src/main/gnome-shell/_shell-base-temp.scss"
sed -i "s#gnome-shell/widgets-46-0#gnome-shell/widgets-${shell_widgets}#" \
  "$src/main/gnome-shell/_shell-base-temp.scss"
sed -i "s#gnome-shell/extensions-46-0#gnome-shell/extensions-${shell_extensions}#" \
  "$src/main/gnome-shell/_shell-base-temp.scss"

install_shell() {
  local c="$1"
  local target="$2"
  local shell_dir="$target/gnome-shell"

  mkdir -p "$shell_dir/assets"

  cp -a "$src/assets/gnome-shell/icons" "$shell_dir/"
  cp -a "$src/main/gnome-shell/pad-osd.css" "$shell_dir/"
  sassc -t expanded "$src/main/gnome-shell/gnome-shell$c.scss" \
    "$shell_dir/gnome-shell.css"

  cp -a "$src/assets/gnome-shell/common-assets/." "$shell_dir/assets/"
  cp -a "$src/assets/gnome-shell/assets$c/." "$shell_dir/assets/"
  cp -a "$src/assets/gnome-shell/theme/." "$shell_dir/assets/"
  cp -a "$src/assets/gnome-shell/activities/activities-apple.svg" \
    "$shell_dir/assets/activities.svg"
  cp -a "$src/assets/gnome-shell/activities/activities-apple.svg" \
    "$shell_dir/assets/activities-white.svg"

  # GNOME Shell expects these at the theme root, not under assets/.
  mv -f "$shell_dir/assets/no-events.svg" "$shell_dir/no-events.svg"
  mv -f "$shell_dir/assets/process-working.svg" "$shell_dir/process-working.svg"
  mv -f "$shell_dir/assets/no-notifications.svg" \
    "$shell_dir/no-notifications.svg"
}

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

  # GNOME Shell
  install_shell "$c" "$target"
}

install_theme Light
install_theme Dark
