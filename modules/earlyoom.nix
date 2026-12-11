{ pkgs, ... }:

let
  notify = pkgs.writeShellScript "earlyoom-notify" ''
    exec ${pkgs.libnotify}/bin/notify-send -u critical "Out of memory" \
      "Killed $EARLYOOM_NAME (pid $EARLYOOM_PID)"
  '';
  # Process names are truncated to 15 characters; killing any of these ends the session.
  # "$$" is systemd's escape for a literal "$".
  sessionProcesses = "^([.]Hyprland-wrapp|start-hyprland|Xwayland|[.]noctalia-wrapp|[.]kitty-wrapped|tmux: server)$$";
in
{
  # Runs as the user, so it can only kill this user's processes (not root-owned containers).
  systemd.user.services.earlyoom = {
    Unit.Description = "Kill the largest process before memory runs out";
    Service = {
      ExecStart = "${pkgs.earlyoom}/bin/earlyoom -r 3600 --sort-by-rss --ignore '${sessionProcesses}' -N ${notify}";
      Restart = "always";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
