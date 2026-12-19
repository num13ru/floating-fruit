{
  lib,
  makeRustPlatform,
  rust,
}:

let
  manifest = (builtins.fromTOML (builtins.readFile ./Cargo.toml)).package;

  rustPlatform = makeRustPlatform {
    cargo = rust;
    rustc = rust;
  };
in
rustPlatform.buildRustPackage {
  pname = manifest.name;
  version = manifest.version;

  src = lib.cleanSource ./.;

  cargoLock.lockFile = ./Cargo.lock;

  meta = {
    description = "Floating Fruit";
    mainProgram = "floating-fruit";
    platforms = lib.platforms.darwin;
  };
}
