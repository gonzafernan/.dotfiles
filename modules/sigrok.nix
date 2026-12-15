{ pkgs, ... }:

{
  # libsigrok bundles the fx2lafw firmware.
  home.packages = [
    pkgs.sigrok-cli
    pkgs.pulseview
  ];

  # Stable path for the one-time sudo copy into /etc/udev/rules.d (see README.md).
  xdg.dataFile."libsigrok/udev".source = "${pkgs.libsigrok}/etc/udev/rules.d";
}
