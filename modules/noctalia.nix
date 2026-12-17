{ noctaliaPkg, lib, pkgs, ... }:

let
  # Pinned, with the OAuth refresh stubbed out: the refresh token rotates, so the plugin
  # refreshing alongside Claude Code can leave either one logged out. It reuses Claude
  # Code's token as-is and shows cached usage while that token is expired.
  claudeUsagePlugin = pkgs.runCommand "noctalia-plugin-claudecode" {
    src = pkgs.fetchFromGitHub {
      owner = "noctalia-dev";
      repo = "community-plugins";
      rev = "2aa247e8fcfee57e520048e02eca3e33dfebfe67";
      sparseCheckout = [ "claudecode" ];
      hash = "sha256-Cl6g+yPwE6YwHInSzO5xA2d+jXDw3ofFfX2m553qMEc=";
    };
  } ''
    mkdir $out
    cp -r $src/claudecode $out/claudecode
    chmod -R u+w $out
    substituteInPlace $out/claudecode/get-claude-usage \
      --replace-fail 'if [ -z "$refresh_token" ]; then' 'if true; then'
  '';
in
{
  # Manual sudo step that has been missed before; see README.md.
  home.activation.checkNoctaliaPam = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -f /etc/pam.d/noctalia ] || [ ! -e /run/wrappers/bin/unix_chkpwd ]; then
      echo ""
      echo "############################################################"
      echo "# WARNING: noctalia's PAM setup is missing or incomplete!  #"
      echo "# The screen lock will NEVER accept your password until    #"
      echo "# you run (see README.md for why):                         #"
      echo "#                                                          #"
      echo "#   sudo cp system/pam.d/noctalia /etc/pam.d/              #"
      echo "#   sudo cp system/tmpfiles.d/nix-pam-wrappers.conf \\"
      echo "#        /etc/tmpfiles.d/                                 #"
      echo "#   sudo systemd-tmpfiles --create \\"
      echo "#        /etc/tmpfiles.d/nix-pam-wrappers.conf             #"
      echo "############################################################"
      echo ""
    fi
  '';

  programs.noctalia = {
    enable = true;
    package = noctaliaPkg;
    extraPackages = [ pkgs.jq pkgs.curl ];
    systemd.enable = true;
    settings = {
      # Explicit sources replace the defaults; later ones shadow earlier copies of a plugin.
      plugins = {
        enabled = [ "jrohland/claudecode" ];
        source = [
          { name = "official"; kind = "git"; location = "https://github.com/noctalia-dev/official-plugins"; enabled = true; }
          { name = "community"; kind = "git"; location = "https://github.com/noctalia-dev/community-plugins"; enabled = true; }
          { name = "nix"; kind = "path"; location = "${claudeUsagePlugin}"; enabled = true; }
        ];
      };
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Catppuccin";
      };
      wallpaper.default.path = "${../wallpapers/wallpaper.jpg}";
      weather.enabled = true;
      location.address = "Toulouse, France";
      calendar = {
        enabled = true;
        account.personal_google = {
          type = "google";
          color = "primary";
        };
      };
      bar.main = {
        margin_edge = 8;
        margin_ends = 8;
        start = [ "workspaces" ];
        center = [ "clock" ];
        end = [ "media" "jrohland/claudecode:pill" "tray" "notifications" "clipboard" "network" "bluetooth" "volume" "battery" "control-center" "session" ];
      };
      widget = {
        media.hide_when_no_media = true;
        tray.drawer = false;
        volume.show_label = false;
        network.show_label = lib.mkDefault false;
        bluetooth.show_label = false;
        battery.display_mode = "graphic";
        clock = {
          format = "{:%a %d %b · %H:%M}";
          font_weight = 600;
        };
      };
      # Inset past Hyprland gaps_out (8) so the window border stays visible.
      notification = {
        position = "bottom_right";
        offset_x = 16;
        offset_y = 16;
        border_color = "primary";
        border_width = 2;
        show_app_name = false;
      };
      keybinds = {
        up = [ "Up" "Shift+ISO_Left_Tab" ];
        down = [ "Down" "Tab" ];
      };
      idle.behavior = {
        lock = {
          timeout = 300;
          action = "lock";
          enabled = true;
        };
        screen-off = {
          timeout = 330;
          action = "screen_off";
          enabled = true;
        };
        suspend = {
          timeout = 600;
          action = "suspend";
          enabled = true;
        };
      };
    };
  };
}
