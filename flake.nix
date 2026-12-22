{
  outputs =
    inputs@{ nixpkgs, ... }:

    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
      ];

      overlays = import ./overlays.nix;

      nixpkgs-for-system = forAllSystems (
        system:
        import nixpkgs {
          inherit system;
          overlays = [ overlays.default ];
          config.allowUnfree = true;
        }
      );

      nixpkgs-for = system: nixpkgs-for-system.${system};
    in
    {
      inherit overlays;

      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs-for system;
        in
        nixpkgs.lib.packagesFromDirectoryRecursive {
          callPackage = nixpkgs.lib.callPackageWith pkgs;
          directory = ./pkgs;
        }
      );

      legacyPackages = forAllSystems nixpkgs-for;

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs-for system;
        in
        {
          inherit (pkgs)
            agentsview-bin
            encoredev
            funes
            hax
            herdr
            jjui
            jujutsu
            kwok
            lumen-diff
            md6el
            otel-tui
            playerctl
            rootbar
            sofka
            terminus-vi
            tuios
            windowtolayer
            zmx-bin
            ;
        }
      );

      formatter = forAllSystems (system: (nixpkgs-for system).nixfmt-tree);
    };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };
}
