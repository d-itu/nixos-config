{ pkgs, lib, ... }:
let
  spawn-terminal = pkgs.writeShellApplication {
    name = "spawn-terminal";
    runtimeInputs = with pkgs; [
      jq
      slurp
      xdg-terminal-exec
      niri
      wl-send-key
    ];
    text = builtins.readFile ./spawn-terminal.sh;
  };

  notify-win-info = pkgs.writeShellScript "notify-win-info" ''
    info="$(niri msg pick-window)"
    dbus-send --session \
      --type=method_call \
      --dest=org.freedesktop.Notifications \
      /org/freedesktop/Notifications \
      org.freedesktop.Notifications.Notify \
      string:"niri" \
      uint32:0 \
      string:"dialog-information" \
      string:"Window Info" \
      string:"$info" \
      array:string: \
      dict:string:variant: \
      int32:8000
  '';
in
{
  wayland.windowManager.niri = {
    settings = {
      include = builtins.path {
        path = ./config.kdl;
      };
      binds = {
        "Mod+Return" = {
          spawn = [ (lib.getExe spawn-terminal) ];
        };
        "Mod+Shift+Return" = {
          spawn = [ (lib.getExe pkgs.xdg-terminal-exec) ];
        };
        "Mod+Shift+P" = {
          spawn = [ (builtins.path { path = notify-win-info; }) ];
        };
      };
    };
  };
}
