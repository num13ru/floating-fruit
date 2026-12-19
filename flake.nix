{
  description = "Floating Fruit development environment";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-26.05-darwin/nixexprs.tar.zst";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mbx = {
      url = "github:jdx/mr-boxington/v1.32.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      rust-overlay,
      mbx,
      ...
    }:
    let
      forEachMac = nixpkgs.lib.genAttrs nixpkgs.lib.platforms.darwin;

      perSystem =
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ rust-overlay.overlays.default ];
          };

          rust = pkgs.rust-bin.stable."1.97.1".minimal.override {
            extensions = [
              "rustfmt"
              "clippy"
            ];
          };

          devPackages = [
            rust
            pkgs.cargo-bundle
            pkgs.rcodesign
          ];
          mbxPackage = mbx.packages.${system}.mbx;
        in
        {
          package = pkgs.callPackage ./package.nix { inherit rust; };

          devShells = {
            default = pkgs.mkShell {
              packages = devPackages;
            };
            mbx = pkgs.mkShell {
              packages = devPackages ++ [ mbxPackage ];
              shellHook = ''
                export PATH="${mbxPackage}/libexec/mbx:$PATH"
              '';
            };
          };
        };
    in
    {
      devShells = forEachMac (system: (perSystem system).devShells);

      packages = forEachMac (
        system:
        let
          inherit (perSystem system) package;
        in
        {
          default = package;
          floating-fruit = package;
        }
      );
    };
}
