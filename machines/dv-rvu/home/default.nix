{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  ...
}:

{
  imports = [
    ../../../profiles/desktop-apps/foot.nix
    ../../../profiles/development/home.nix
    ../../../profiles/editors/home.nix
    ../../../profiles/shell/home.nix
    ../../../profiles/work/home.nix
    ../../../profiles/workstation/home.nix
  ];

  # New config
  targets.genericLinux.enable = true;
  nix.package = pkgs.nix;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Tailscale comes from the company's apt package on this machine, not Nix.
  # The workstation profile enables the systray (and its Nix tailscale package).
  services.tailscale-systray.enable = lib.mkForce false;

  # Make the multi-user Nix installation available in shell sessions.
  home.sessionPath = [
    "/nix/var/nix/profiles/default/bin"
  ];

  systemd.user.services.proton-pass-ssh-load.Service = {
    # This machine's SSH agent is the GCR one rather than ssh-agent.service.
    Environment = lib.mkForce [
      "PROTON_PASS_LINUX_KEYRING=dbus"
      "SSH_AUTH_SOCK=/run/user/1000/gcr/ssh"
    ];
    # Work keys only: keep personal SSH keys out of this machine's agent.
    ExecStart = lib.mkForce "${pkgs-unstable.proton-pass-cli}/bin/pass-cli ssh-agent load --vault-name RVU";
  };

  home.packages = with pkgs; [
    bat
    btop
    curl
    dig
    eza
    fd
    file
    fzf
    gnumake
    htop
    jq
    lsof
    ripgrep
    tmux
    tree
    unzip
    vim
    wget
    xh

    # Nix tooling
    nixfmt
    nvd
  ];

  home.username = "dewaldv";
  home.homeDirectory = "/home/dewaldv";
  home.stateVersion = "22.11";

  programs.home-manager.enable = true;

  # Tool version manager
  programs.mise = {
    enable = true;
    enableZshIntegration = true;
    package = pkgs-unstable.mise;
  };
}
