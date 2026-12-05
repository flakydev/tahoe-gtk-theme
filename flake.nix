{
  description = "MacTahoe GTK, GNOME Shell and icon themes packaged for Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    mactahoe-gtk-theme = {
      url = "github:vinceliuice/MacTahoe-gtk-theme/1e45e19f510edb8cde18fa84d6cd5319f60b086b";
      flake = false;
    };

    mactahoe-icon-theme = {
      url = "github:vinceliuice/MacTahoe-icon-theme/839848b9a8a38a92a6936e30c4abe35cc6f2546d";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      mactahoe-gtk-theme,
      mactahoe-icon-theme,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems =
        fn:
        nixpkgs.lib.genAttrs systems (
          system:
          fn {
            inherit system;
            pkgs = nixpkgs.legacyPackages.${system};
          }
        );
    in
    {
      packages = forAllSystems (
        { pkgs, system }:
        {
          mactahoe-gtk-theme = pkgs.callPackage ./pkgs/gtk-theme.nix {
            src = mactahoe-gtk-theme;
          };

          mactahoe-icon-theme = pkgs.callPackage ./pkgs/icon-theme.nix {
            src = mactahoe-icon-theme;
          };

          default = self.packages.${system}.mactahoe-gtk-theme;
        }
      );

      checks = forAllSystems ({ pkgs, ... }: {
        inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) mactahoe-gtk-theme mactahoe-icon-theme;
      });
    };
}
