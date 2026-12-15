{ lib, pkgs, ... }:

{
  home.packages = [ pkgs.zathura ];

  # Appended to the [Default Applications] section that imv.nix starts.
  xdg.configFile."hyprland-mimeapps.list".text =
    lib.mkAfter "application/pdf=org.pwmt.zathura-pdf-mupdf.desktop\n";
}
