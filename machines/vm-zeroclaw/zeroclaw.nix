{
  lib,
  pkgs,
  pkgs-unstable,
  nixos-private,
  ...
}:

let
  inherit (nixos-private.private.infrastructure) ports;
in
{
  environment.systemPackages = with pkgs; [
    git
    github-cli
    pkgs-unstable.codex
    pkgs-unstable.opencode
    pkgs-unstable.zeroclaw
  ];

  services.openssh.settings.PermitRootLogin = lib.mkForce "yes";

  users.users = {
    root.openssh.authorizedKeys.keys = [
      nixos-private.private.keys.personal.ssh.pub
    ];
  };

  services.zeroclaw.instances.main.package = pkgs-unstable.zeroclaw;

  # Manage /var/lib/zeroclaw-main/config.toml through the ZeroClaw UI.
  # The upstream startup hook overwrites it, including saved pairing tokens.
  systemd.services.zeroclaw-main.serviceConfig.ExecStartPre = lib.mkForce [ ];

  networking.firewall.allowedTCPPorts = [
    ports.zeroclaw_gateway
  ];
}
