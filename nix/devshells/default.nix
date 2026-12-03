{
  inputs,
  outputs,
  system,
  pkgs,
}: let
  inherit (pkgs) lib;
  packages = outputs.packages.${system};

  rustToolchain = with inputs.fenix.packages.${system};
    combine [
      latest.cargo
      latest.rustc
      latest.clippy
      latest.rustfmt
      latest.rust-src
      targets.wasm32-unknown-emscripten.latest.rust-std
    ];

  commonPackages = with pkgs; [
    just
    cmake
    clang
    rustToolchain
    cargo-flamegraph
    perf
    curl
    git
    gnutar
    xz
  ];

  mkFrontendShell = {
    name,
    package,
    inputsFrom ? [],
    env ? {},
  }:
    pkgs.mkShell {
      inherit name;
      # listed before the package inputs, so fenix shadows the cargo and rustc of nixpkgs
      packages = commonPackages;
      inputsFrom = [package] ++ inputsFrom;

      env =
        {
          DISPLAY_FEATURES = toString package.buildFeatures;
          NIX_CFLAGS_COMPILE = package.NIX_CFLAGS_COMPILE;
          LD_LIBRARY_PATH = lib.makeLibraryPath package.buildInputs;
          RUST_SRC_PATH = "${rustToolchain}/lib/rustlib/src/rust/library";
        }
        // env;
    };

  latex = pkgs.callPackage ./latex.nix {inherit commonPackages;};
  wasm = pkgs.callPackage ./wasm.nix {inherit rustToolchain;};

  x11 = mkFrontendShell {
    name = "x11";
    package = packages.debugger;

    env = {
      inherit (latex) LATEXMKOPTS;
      __GLX_VENDOR_LIBRARY_NAME = "mesa";
    };
  };

  wayland = mkFrontendShell {
    name = "wayland";
    inputsFrom = [latex];
    package = packages.debugger-wayland;
  };

  drm = mkFrontendShell {
    name = "drm";
    package = packages.console;
  };
in {
  inherit x11 wayland drm wasm latex;
  default = wayland;
}
