{ pkgs, lib, ... }:

let
  imv = pkgs.imv;
  # imv-dir resolves imv through PATH, which launchers don't have.
  openInDirectory = pkgs.writeShellScript "imv-open-in-directory" ''
    if [ $# -ge 2 ]; then
      exec ${imv}/bin/imv "$@"
    else
      exec ${imv}/bin/imv -n "$1" "$(${pkgs.coreutils}/bin/dirname "$1")"
    fi
  '';
  imageMimeTypes = [
    "image/png"
    "image/jpeg"
    "image/gif"
    "image/webp"
    "image/svg+xml"
    "image/bmp"
    "image/tiff"
    "image/heif"
    "image/avif"
    "image/jxl"
  ];
in
{
  home.packages = [ imv ];

  xdg.dataFile."applications/imv.desktop".source =
    pkgs.runCommand "imv.desktop" { } ''
      substitute ${imv}/share/applications/imv.desktop $out \
        --replace-fail "Exec=imv" "Exec=${openInDirectory}"
    '';

  # Desktop-specific list: outranks ~/.config/mimeapps.list, which apps rewrite at will.
  xdg.configFile."hyprland-mimeapps.list".text = ''
    [Default Applications]
    ${lib.concatMapStringsSep "\n" (mimeType: "${mimeType}=imv.desktop") imageMimeTypes}
  '';
}
