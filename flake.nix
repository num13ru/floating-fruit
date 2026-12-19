{
  description = "Floating Fruit development environment";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    nixpkgs-darwin.url = "https://channels.nixos.org/nixpkgs-26.05-darwin/nixexprs.tar.zst";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mbx = {
      url = "github:jdx/mr-boxington/v1.32.0";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-darwin,
      rust-overlay,
      mbx,
      ...
    }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    in
    {
      devShells = nixpkgs.lib.genAttrs systems (
        system:
        let
          # Keep Intel Mac support and match the cached Apple Silicon toolchain.
          source = if nixpkgs.lib.hasSuffix "-darwin" system then nixpkgs-darwin else nixpkgs;
          pkgs = import source {
            inherit system;
            overlays = [ rust-overlay.overlays.default ];
          };
          rust = pkgs.rust-bin.stable."1.97.1".minimal.override {
            extensions = [
              "rustfmt"
              "clippy"
            ];
          };
          mbxPackage = mbx.packages.${system}.mbx;
        in
        {
          default = pkgs.mkShell {
            packages = [ rust ];
          };
          mbx = pkgs.mkShell {
            packages = [
              rust
              mbxPackage
            ];
            shellHook = ''
              export PATH="${mbxPackage}/libexec/mbx:$PATH"
            '';
          };
        }
      );
    };
}
