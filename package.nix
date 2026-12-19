{
  lib,
  makeRustPlatform,
  rcodesign,
  rust,
  stdenv,
}:

let
  manifest = (builtins.fromTOML (builtins.readFile ./Cargo.toml)).package;
  bundle = manifest.metadata.bundle;
  icon = builtins.head bundle.icon;
  infoPlist = builtins.toFile "Info.plist" (
    lib.generators.toPlist { escape = true; } {
      CFBundleDisplayName = bundle.name;
      CFBundleExecutable = bundle.name;
      CFBundleIconFile = baseNameOf icon;
      CFBundleIdentifier = bundle.identifier;
      CFBundleInfoDictionaryVersion = "6.0";
      CFBundleName = bundle.name;
      CFBundlePackageType = "APPL";
      CFBundleShortVersionString = manifest.version;
      CFBundleVersion = manifest.version;
      LSApplicationCategoryType = "public.app-category.${lib.toLower bundle.category}";
      LSMinimumSystemVersion = stdenv.hostPlatform.darwinMinVersion;
      NSAppleEventsUsageDescription = "Floating Fruit reads the current track and controls playback in Music.";
      NSHighResolutionCapable = true;
    }
  );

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

  # A standalone app must not reference the Nix store.
  allowedReferences = [ ];

  nativeBuildInputs = [ rcodesign ];
  env.appName = bundle.name;

  postInstall = ''
    contents="Applications/$appName.app/Contents"
    mkdir -p "$out/$contents/MacOS" "$out/$contents/Resources"
    install -m644 ${infoPlist} "$out/$contents/Info.plist"
    install -m644 ${lib.escapeShellArg icon} "$out/$contents/Resources/"
    mv "$out/bin/$pname" "$out/$contents/MacOS/$appName"
    ln -s "../$contents/MacOS/$appName" "$out/bin/$pname"
  '';

  # Seal the app after the executable has been stripped and fixed up.
  postFixup = ''
    rcodesign sign "$out/Applications/$appName.app"
  '';

  meta = {
    description = bundle.name;
    mainProgram = manifest.name;
    platforms = lib.platforms.darwin;
  };
}
