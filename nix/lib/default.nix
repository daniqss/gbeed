{inputs, ...}: {
  # creates firmware blob encoders for SPI panels driven by `panel-mipi-dbi`
  mipi-dbi = import ./mipi-dbi.nix {inherit (inputs.nixpkgs) lib;};
}
