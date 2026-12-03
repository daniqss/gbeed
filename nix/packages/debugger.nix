{
  lib,
  rustPlatform,
  cmake,
  clang,
  pkg-config,
  libGL,
  libx11,
  libxrandr,
  libxinerama,
  libxcursor,
  libxi,
  wayland,
  libxkbcommon,
  glfw,
  alsa-lib,
  rustSource,
  # toggle wayland: (packages.debugger.override {withWayland = true;})
  withWayland ? false,
}: let
  inherit ((lib.importTOML ../../frontends/debugger/Cargo.toml).package) name version description repository;

  platformPackages =
    if withWayland
    then [wayland libxkbcommon alsa-lib glfw]
    else [libGL libx11 libxrandr libxinerama libxcursor libxi alsa-lib];
in
  rustPlatform.buildRustPackage {
    pname = name;
    inherit version;

    src = rustSource;
    cargoLock = {
      lockFile = ../../Cargo.lock;
      allowBuiltinFetchGit = true;
    };

    nativeBuildInputs = [cmake clang pkg-config rustPlatform.bindgenHook];
    buildInputs = platformPackages;
    buildFeatures = lib.optionals withWayland ["raylib/wayland" "raylib/USE_EXTERNAL_GLFW"];
    cargoBuildFlags = ["-p" name];

    # raylib's vendored jar_mod.h triggers -Wstringop-overflow warnings
    env.NIX_CFLAGS_COMPILE = "-Wno-error";

    postFixup = ''
      patchelf --add-rpath ${lib.makeLibraryPath platformPackages} $out/bin/${name}
    '';

    meta = with lib; {
      inherit description;
      homepage = repository;
      mainProgram = name;
      license = licenses.gpl2Only;
      platforms = platforms.linux;
    };
  }
