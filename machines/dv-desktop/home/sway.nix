{
  lib,
  pkgs,
  ...
}:

let
  # Sway has no per-window adaptive sync rule, and for_window only runs when a
  # window first matches, so follow window and workspace events instead.
  adaptive-sync-fullscreen = pkgs.writeShellApplication {
    name = "adaptive-sync-fullscreen";
    runtimeInputs = with pkgs; [
      jq
      sway
    ];
    text = ''
      output="$1"
      app_id="$2"

      update() {
        local want have
        want=$(swaymsg -r -t get_tree | jq -r --arg output "$output" --arg app "$app_id" '
          [.nodes[] | select(.name == $output) | .. | objects
            | select(.app_id? == $app and .visible and .fullscreen_mode > 0)]
          | if length > 0 then "enabled" else "disabled" end')
        # Ask sway each time, as a config reload resets the output.
        have=$(swaymsg -r -t get_outputs | jq -r --arg output "$output" '
          .[] | select(.name == $output) | .adaptive_sync_status')

        if [[ -n "$have" && "$want" != "$have" ]]; then
          if [[ "$want" == enabled ]]; then
            swaymsg -q output "$output" adaptive_sync on || true
          else
            swaymsg -q output "$output" adaptive_sync off || true
          fi
        fi
      }

      swaymsg -r -m -t subscribe '["window", "workspace"]' | {
        update
        while read -r _; do
          update
        done
      }
    '';
  };
in
{
  wayland.windowManager.sway.config = {
    input = {
      "*" = {
        xkb_layout = "us";
        xkb_variant = "altgr-intl";
      };
    };

    output = {
      "DP-1" = {
        mode = "3440x1440@165Hz";
        adaptive_sync = "off";
        render_bit_depth = "10";
      };
    };
  };

  programs.waybar.settings = {
    mainBar = {
      temperature = {
        hwmon-path = "/sys/class/hwmon/hwmon3/temp1_input";
      };
    };
  };

  services.swayidle.enable = false;

  # Adaptive sync only while WoW is fullscreen
  systemd.user.services.adaptive-sync-fullscreen = {
    Unit = {
      Description = "Enable adaptive sync while WoW is fullscreen";
      PartOf = [ "sway-session.target" ];
      After = [ "sway-session.target" ];
    };
    Service = {
      ExecStart = "${lib.getExe adaptive-sync-fullscreen} DP-1 wow.exe";
      Restart = "always";
      RestartSec = 5;
    };
    Install.WantedBy = [ "sway-session.target" ];
  };
}
