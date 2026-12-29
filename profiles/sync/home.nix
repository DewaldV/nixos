{
  config,
  pkgs,
  lib,
  osConfig,
  nixos-private,
  ...
}:

let
  hostname = osConfig.networking.hostName or (builtins.getEnv "HOSTNAME");
  syncthingConfig = nixos-private.private.syncthing;
  peers = lib.filterAttrs (deviceName: _: deviceName != hostname) syncthingConfig.devices;

  certName = "syncthing-${hostname}-cert";
  keyName = "syncthing-${hostname}-key";
  cert = config.age.secrets.${certName}.path;
  key = config.age.secrets.${keyName}.path;
in
{
  age.secrets = {
    ${certName}.file = nixos-private.secrets.${certName};
    ${keyName}.file = nixos-private.secrets.${keyName};
  };

  # The cert and key must be decrypted before Syncthing copies them. Otherwise its
  # first start fails and syncthing-init is skipped for the whole boot.
  systemd.user.services.syncthing.Unit = {
    After = [ "agenix.service" ];
    Wants = [ "agenix.service" ];
  };

  services.syncthing = {
    enable = true;

    cert = cert;
    key = key;

    settings = {

      options = {
        urAccepted = 3; # Accept v3 analytics
        globalAnnounceEnabled = false; # Disable global discovery
        relaysEnabled = false; # Disable relay servers too
        localAnnounceEnabled = true; # Keep local network discovery
      };

      devices = peers;

      folders = lib.mapAttrs (
        name: folder:
        folder
        // {
          devices = builtins.attrNames peers;
        }
      ) syncthingConfig.folders;
    };
  };
}
