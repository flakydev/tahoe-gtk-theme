#!/usr/bin/env bash
# Nix-native build of the MacTahoe icon theme.
# Only the default accent, with the base, light and dark variants.
# The bold panel-icon set is always used. Cursor and accent variants are
# intentionally not installed.
set -euo pipefail

: "${SRC:?}"
: "${out:?}"

theme_root="$out/share/icons"
mkdir -p "$theme_root"

link_scaled_dirs() {
  local dir="$1" sub
  for sub in \
    actions animations apps categories devices emotes emblems mimes places \
    preferences status; do
    ln -sf "$sub" "$dir/$sub@2x"
  done
}

# Base theme; light and dark both link back to this one.
install_base() {
  local dir="$theme_root/MacTahoe"

  mkdir -p "$dir/status"
  cp -a --no-preserve=mode "$SRC/COPYING" "$SRC/AUTHORS" "$dir/"
  cp -a --no-preserve=mode "$SRC/src/index.theme" "$dir/index.theme"

  cp -a --no-preserve=mode \
    "$SRC/src/"{actions,animations,apps,categories,devices,emotes,emblems,mimes,places,preferences} \
    "$dir/"
  cp -a --no-preserve=mode "$SRC/src/status/"{16,22,24,32,symbolic} "$dir/status/"

  # Bold panel icons are the default.
  cp -a --no-preserve=mode "$SRC/bold/." "$dir/"

  rm -f \
    "$dir/places/scalable/user-trash-dark.svg" \
    "$dir/places/scalable/user-trash-full-dark.svg"

  cp -a --no-preserve=mode \
    "$SRC/links/"{actions,apps,categories,devices,emotes,emblems,mimes,places,status,preferences} \
    "$dir/"

  link_scaled_dirs "$dir"
}

install_light() {
  local base="MacTahoe"
  local dir="$theme_root/MacTahoe-light"

  mkdir -p "$dir/status"
  cp -a --no-preserve=mode "$SRC/COPYING" "$SRC/AUTHORS" "$dir/"
  cp -a --no-preserve=mode "$SRC/src/index.theme" "$dir/index.theme"
  sed -i "s/MacTahoe/${base}-light/g" "$dir/index.theme"

  cp -a --no-preserve=mode "$SRC/src/status/"{16,22,24,32} "$dir/status/"

  # Bold panel icons are the default.
  cp -a --no-preserve=mode "$SRC/bold/status/"{16,22,24} "$dir/status/"

  find "$dir/status/"{16,22,24,32} -maxdepth 1 -type f -name '*.svg' \
    -exec sed -i 's/#f2f2f2/#363636/g' {} +

  cp -a --no-preserve=mode "$SRC/links/status/"{16,22,24,32} "$dir/status/"

  ln -s "../${base}/actions" "$dir/actions"
  ln -s "../${base}/animations" "$dir/animations"
  ln -s "../${base}/apps" "$dir/apps"
  ln -s "../${base}/categories" "$dir/categories"
  ln -s "../${base}/devices" "$dir/devices"
  ln -s "../${base}/emotes" "$dir/emotes"
  ln -s "../${base}/emblems" "$dir/emblems"
  ln -s "../${base}/mimes" "$dir/mimes"
  ln -s "../${base}/places" "$dir/places"
  ln -s "../${base}/preferences" "$dir/preferences"
  ln -s "../../${base}/status/symbolic" "$dir/status/symbolic"

  link_scaled_dirs "$dir"
}

install_dark() {
  local base="MacTahoe"
  local dir="$theme_root/MacTahoe-dark"

  mkdir -p "$dir"/{apps,categories,emblems,devices,mimes,places,status}
  cp -a --no-preserve=mode "$SRC/COPYING" "$SRC/AUTHORS" "$dir/"
  cp -a --no-preserve=mode "$SRC/src/index.theme" "$dir/index.theme"
  sed -i "s/MacTahoe/${base}-dark/g" "$dir/index.theme"

  cp -a --no-preserve=mode "$SRC/src/actions" "$dir/"
  cp -a --no-preserve=mode "$SRC/src/apps/"{16,22,32,symbolic} "$dir/apps/"
  cp -a --no-preserve=mode "$SRC/src/categories/"{22,symbolic} "$dir/categories/"
  cp -a --no-preserve=mode "$SRC/src/emblems/symbolic" "$dir/emblems/"
  cp -a --no-preserve=mode "$SRC/src/mimes/symbolic" "$dir/mimes/"
  cp -a --no-preserve=mode "$SRC/src/devices/"{16,22,24,32,symbolic} "$dir/devices/"
  cp -a --no-preserve=mode "$SRC/src/places/"{16,22,24,scalable,symbolic} "$dir/places/"
  cp -a --no-preserve=mode "$SRC/src/status/symbolic" "$dir/status/"

  # Bold panel icons are the default.
  cp -a --no-preserve=mode "$SRC/bold/actions/symbolic/." "$dir/actions/symbolic/"
  cp -a --no-preserve=mode "$SRC/bold/apps/symbolic/." "$dir/apps/symbolic/"
  cp -a --no-preserve=mode "$SRC/bold/devices/symbolic/." "$dir/devices/symbolic/"
  cp -a --no-preserve=mode "$SRC/bold/status/symbolic/." "$dir/status/symbolic/"

  mv -f "$dir/places/scalable/user-trash-dark.svg" \
    "$dir/places/scalable/user-trash.svg"
  mv -f "$dir/places/scalable/user-trash-full-dark.svg" \
    "$dir/places/scalable/user-trash-full.svg"

  find \
    "$dir/actions/16" "$dir/actions/22" "$dir/actions/24" \
    "$dir/devices/16" "$dir/devices/22" "$dir/devices/24" \
    "$dir/places/16" "$dir/places/22" "$dir/places/24" \
    -maxdepth 1 -type f -name '*.svg' \
    -exec sed -i 's/#363636/#dedede/g' {} +
  find "$dir/apps/"{16,22,32} -maxdepth 1 -type f -name '*.svg' \
    -exec sed -i 's/#363636/#dedede/g' {} +
  find "$dir/categories/22" -maxdepth 1 -type f -name '*.svg' \
    -exec sed -i 's/#363636/#dedede/g' {} +
  find "$dir/actions/32" "$dir/devices/32" -maxdepth 1 -type f -name '*.svg' \
    -exec sed -i 's/#363636/#dedede/g' {} +
  find \
    "$dir/actions/symbolic" "$dir/apps/symbolic" "$dir/categories/symbolic" \
    "$dir/emblems/symbolic" "$dir/devices/symbolic" "$dir/mimes/symbolic" \
    "$dir/places/symbolic" "$dir/status/symbolic" \
    -maxdepth 1 -type f -name '*.svg' \
    -exec sed -i 's/#363636/#dedede/g' {} +

  cp -a --no-preserve=mode "$SRC/links/actions/"{16,22,24,32,symbolic} "$dir/actions/"
  cp -a --no-preserve=mode "$SRC/links/devices/"{16,22,24,32,symbolic} "$dir/devices/"
  cp -a --no-preserve=mode "$SRC/links/places/"{16,22,24,scalable,symbolic} "$dir/places/"
  cp -a --no-preserve=mode "$SRC/links/apps/"{16,22,32,symbolic} "$dir/apps/"
  cp -a --no-preserve=mode "$SRC/links/categories/"{22,symbolic} "$dir/categories/"
  cp -a --no-preserve=mode "$SRC/links/mimes/symbolic" "$dir/mimes/"
  cp -a --no-preserve=mode "$SRC/links/status/symbolic" "$dir/status/"

  ln -s "../${base}/animations" "$dir/animations"
  ln -s "../${base}/emotes" "$dir/emotes"
  ln -s "../${base}/preferences" "$dir/preferences"
  ln -s "../../${base}/categories/32" "$dir/categories/32"
  ln -s "../../${base}/emblems/16" "$dir/emblems/16"
  ln -s "../../${base}/emblems/22" "$dir/emblems/22"
  ln -s "../../${base}/emblems/24" "$dir/emblems/24"
  ln -s "../../${base}/mimes/16" "$dir/mimes/16"
  ln -s "../../${base}/mimes/22" "$dir/mimes/22"
  ln -s "../../${base}/mimes/scalable" "$dir/mimes/scalable"
  ln -s "../../${base}/apps/scalable" "$dir/apps/scalable"
  ln -s "../../${base}/devices/scalable" "$dir/devices/scalable"
  ln -s "../../${base}/status/16" "$dir/status/16"
  ln -s "../../${base}/status/22" "$dir/status/22"
  ln -s "../../${base}/status/24" "$dir/status/24"
  ln -s "../../${base}/status/32" "$dir/status/32"

  link_scaled_dirs "$dir"
}

install_base
install_light
install_dark
