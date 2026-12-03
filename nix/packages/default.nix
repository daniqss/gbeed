{
  outputs,
  pkgs,
  ...
}: let
  # only the cargo workspace, so editing docs or nix files does not rebuild the frontends
  rustSource = pkgs.lib.fileset.toSource {
    root = ../..;
    fileset = pkgs.lib.fileset.unions [
      ../../Cargo.toml
      ../../Cargo.lock
      ../../core
      ../../frontends
    ];
  };

  console = pkgs.callPackage ./console.nix {inherit rustSource;};
  debugger = pkgs.callPackage ./debugger.nix {inherit rustSource;};
in {
  inherit console debugger;
  debugger-wayland = debugger.override {withWayland = true;};
  default = console;

  console-gamepi13 = console.override {withGamepi13 = true;};

  # panel initialisation blob for the gamepi13
  inherit
    (import ./gamepi13 {
      inherit (outputs) lib;
      inherit pkgs;
    })
    gamepi13-panel
    ;
}
