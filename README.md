# MacTahoe GTK & Icon Themes for Nix

Nix packages for the [MacTahoe GTK
theme](https://github.com/vinceliuice/MacTahoe-gtk-theme) and the [MacTahoe
icon theme](https://github.com/vinceliuice/MacTahoe-icon-theme).

This repository is packages-only:

- No Home Manager module.
- No NixOS module.
- No GNOME Shell, Cinnamon, XFWM, Metacity, Plank, Unity, or other desktop
  theme files.
- No GDM, Firefox, Flatpak, cursor, or other installer tweaks.
- No accent variants. Only the default accent, in Light and Dark.

The packages install files. They do not select the theme for you; use your
normal GTK configuration for that.

## Outputs

| Output | Description |
| --- | --- |
| `packages.<system>.mactahoe-gtk-theme` | GTK 2/3/4 theme files for `MacTahoe-Light` and `MacTahoe-Dark` |
| `packages.<system>.mactahoe-icon-theme` | `MacTahoe`, `MacTahoe-light`, and `MacTahoe-dark` icon themes |
| `packages.<system>.default` | The GTK theme package |

The upstream theme sources are pinned as `flake = false` inputs in
`flake.lock`; nothing is vendored into this repository.

## Usage

### Flake input

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    mac-gtk = {
      url = "github:flakydev/mactahoe-gtk-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

### Add the packages to `home.packages`

```nix
{ inputs, pkgs, ... }:
{
  home.packages = [
    inputs.mac-gtk.packages.${pkgs.system}.mactahoe-gtk-theme
    inputs.mac-gtk.packages.${pkgs.system}.mactahoe-icon-theme
  ];
}
```

That only installs the files. To select them, set the GTK theme and icon theme
with whatever mechanism you already use. For example, with Home Manager's
built-in GTK options (this repository does not provide a module):

```nix
{ inputs, pkgs, ... }:
{
  home.packages = [
    inputs.mac-gtk.packages.${pkgs.system}.mactahoe-gtk-theme
    inputs.mac-gtk.packages.${pkgs.system}.mactahoe-icon-theme
  ];

  gtk = {
    enable = true;

    theme = {
      name = "MacTahoe-Dark";
      package = inputs.mac-gtk.packages.${pkgs.system}.mactahoe-gtk-theme;
    };

    iconTheme = {
      name = "MacTahoe-dark";
      package = inputs.mac-gtk.packages.${pkgs.system}.mactahoe-icon-theme;
    };

    gtk4.theme = {
      name = "MacTahoe-Dark";
      package = inputs.mac-gtk.packages.${pkgs.system}.mactahoe-gtk-theme;
    };

    colorScheme = "dark";
  };
}
```

For the light variant, use `MacTahoe-Light`, `MacTahoe-light`, and
`colorScheme = "light"`.

### NixOS system packages

```nix
{ inputs, pkgs, ... }:
{
  environment.systemPackages = [
    inputs.mac-gtk.packages.${pkgs.system}.mactahoe-gtk-theme
    inputs.mac-gtk.packages.${pkgs.system}.mactahoe-icon-theme
  ];
}
```

This only installs the files system-wide. Theme selection is still up to your
GTK/desktop configuration.

### Build directly

```console
$ nix build .#mactahoe-gtk-theme .#mactahoe-icon-theme
$ ls result/share/themes result-1/share/icons
```

Or install them imperatively:

```console
$ nix profile install .#mactahoe-gtk-theme .#mactahoe-icon-theme
```

### tack

If your flake resolves inputs through [tack](https://github.com/manic-systems/tack),
add a pin:

```toml
# .tack/pins.toml
[inputs.mac-gtk]
url = "github:flakydev/mactahoe-gtk-theme"
```

Run `tack update`, then use `inputs.mac-gtk.packages.${pkgs.system}...` in
`home.packages` as shown above.

## Theme names

```text
MacTahoe-Light
MacTahoe-Dark

MacTahoe
MacTahoe-light
MacTahoe-dark
```

## Updating

Upstream revisions are pinned in `flake.lock`:

```console
$ nix flake update
```

To bump only the themes:

```console
$ nix flake update mactahoe-gtk-theme mactahoe-icon-theme
```

## Layout

```text
flake.nix                    flake inputs, packages, checks
pkgs/gtk-theme.nix           GTK theme derivation
pkgs/build-gtk-theme.sh      GTK 2/3/4 theme build script
pkgs/icon-theme.nix          icon theme derivation
pkgs/build-icon-theme.sh     icon theme build script
```

## Credits and licenses

The themes are created by [Vince Liuice](https://github.com/vinceliuice):

- [MacTahoe-gtk-theme](https://github.com/vinceliuice/MacTahoe-gtk-theme) —
  MIT license (based on the WhiteSur GTK theme by the WhiteSur Developers).
- [MacTahoe-icon-theme](https://github.com/vinceliuice/MacTahoe-icon-theme) —
  GPL-3.0 license.

This repository only contains the Nix packaging.
