{ config, lib, pkgs, ... }:

let
  internal = "eDP-1,preferred,auto,1.333333";
  hyprctl = "${config.wayland.windowManager.hyprland.finalPackage}/bin/hyprctl";
  grep = "${pkgs.gnugrep}/bin/grep";
  # The lid-open event is lost across suspend, so never leave eDP-1 as the only output disabled.
  disableInternalIfDocked = pkgs.writeShellScript "disable-internal-if-docked" ''
    if ${hyprctl} monitors | ${grep} '^Monitor ' | ${grep} -qv 'eDP-1'; then
      ${hyprctl} keyword monitor eDP-1,disable
    fi
  '';
in
{
  imports = [ ../home.nix ../modules/sigrok.nix ];

  home.username = "dell-1";
  home.homeDirectory = "/home/dell-1";

  programs.git.settings.user = {
    name = "Gonzalo Fernandez";
    email = "gonzalo.fernandez@nimbleone.io";
  };

  home.packages = [ pkgs.glab ];

  # 2560x1600 has no clean 1.5 divisor; 1.333333 gives a 1920x1200 workspace.
  wayland.windowManager.hyprland.settings.monitor = [
    internal
    "desc:Samsung Electric Company LS27AG32x H9JX100364,preferred,auto,1"
  ];

  # kitty's font_size is the last one in the file; this overrides config/kitty/kitty.conf.
  programs.kitty.extraConfig = lib.mkAfter "font_size 9.0";

  programs.noctalia.settings.widget.network.show_label = true;

  wayland.windowManager.hyprland.settings.bindl = [
    ", switch:on:Lid Switch, exec, ${disableInternalIfDocked}"
    ", switch:off:Lid Switch, exec, ${hyprctl} keyword monitor \"${internal}\""
  ];
  # Reloads and logins re-enable every monitor, so re-apply a closed lid on each config load.
  wayland.windowManager.hyprland.settings.exec = [
    "${grep} -q closed /proc/acpi/button/lid/*/state && ${disableInternalIfDocked}"
  ];

  # The external outputs hang off the NVIDIA GPU. Must match the host driver
  # exactly (cat /sys/module/nvidia/version); bump together with apt, see README.md.
  targets.genericLinux.gpu.nvidia = {
    enable = true;
    version = "595.112.07";
    sha256 = "sha256-Gjjs1Tii2mIypzMBhAY69Z6fyUbJCMylVb0HkJhIufA=";
  };
}
