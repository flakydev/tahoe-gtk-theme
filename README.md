Nix packages for the [MacTahoe GTK theme](https://github.com/vinceliuice/MacTahoe-gtk-theme) and [MacTahoe icon theme](https://github.com/vinceliuice/MacTahoe-icon-theme).

This repository is packages-only:

- No NixOS/Home Manager module.
- No other tweaks.
- No other accent variants. Only Light and Dark.
- The icon themes always use bold set.

## Usage

### Tack

```toml
[inputs.tahoe-gtk-theme]
url = "github:flakydev/tahoe-gtk-theme"
```

### Flake input

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    tahoe-gtk-theme = {
      url = "github:flakydev/mactahoe-gtk-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

### Installation

NixOS:

```nix
{ inputs, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    inputs.tahoe.packages.${pkgs.stdenv.hostPlatform.system}.mactahoe-gtk-theme
    inputs.tahoe.packages.${pkgs.stdenv.hostPlatform.system}.mactahoe-icon-theme
  ];
}
```

Home Manager:
```nix
{ inputs, pkgs, ... }:
{
  home.packages = [
    inputs.tahoe-gtk-theme.packages.${pkgs.stdenv.hostPlatform.system}.mactahoe-gtk-theme
    inputs.tahoe-gtk-theme.packages.${pkgs.stdenv.hostPlatform.system}.mactahoe-icon-theme
  ];
}
```

```nix
{ inputs, pkgs, ... }:
{
  home.packages = [
    inputs.tahoe-gtk-theme.packages.${pkgs.stdenv.hostPlatform.system}.mactahoe-gtk-theme
    inputs.tahoe-gtk-theme.packages.${pkgs.stdenv.hostPlatform.system}.mactahoe-icon-theme
  ];

  gtk = {
    enable = true;

    theme = {
      name = "MacTahoe-Dark";
      package = inputs.tahoe-gtk-theme.packages.${pkgs.stdenv.hostPlatform.system}.mactahoe-gtk-theme;
    };

    iconTheme = {
      name = "MacTahoe-dark";
      package = inputs.tahoe-gtk-theme.packages.${pkgs.stdenv.hostPlatform.system}.mactahoe-icon-theme;
    };

    gtk4.theme = {
      name = "MacTahoe-Dark";
      package = inputs.tahoe-gtk-theme.packages.${pkgs.stdenv.hostPlatform.system}.mactahoe-gtk-theme;
    };

    colorScheme = "dark";
  };
}
```

For the light variant, use `MacTahoe-Light`, `MacTahoe-light`, and
`colorScheme = "light"`.
