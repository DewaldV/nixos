{
  config,
  lib,
  pkgs,
  ...
}:

let
  summon-window = pkgs.writeShellApplication {
    name = "summon-window";
    runtimeInputs = with pkgs; [
      fuzzel
      jq
      sway
    ];
    text = builtins.readFile ./summon-window.sh;
  };
in
{
  options.profiles.sway.summonWindowKey = lib.mkOption {
    type = lib.types.str;
    default = "${config.wayland.windowManager.sway.config.modifier}+Shift+Ctrl+w";
    description = "Sway shortcut to bring a window to the current workspace.";
  };

  config.wayland.windowManager.sway.config.keybindings = lib.mkOptionDefault {
    "${config.profiles.sway.summonWindowKey}" = "exec ${lib.getExe summon-window}";
  };
}
