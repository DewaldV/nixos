{
  config,
  pkgs,
  pkgs-unstable,
  ...
}:

let
  # Nixpkgs' older x/tools cannot read Go 1.27 export data. Remove this override
  # once unconvert includes https://github.com/mdempsky/unconvert/pull/71.
  unconvert = pkgs.unconvert.overrideAttrs {
    version = "0-unstable-2026-10-20";
    src = pkgs.fetchFromGitHub {
      owner = "mdempsky";
      repo = "unconvert";
      rev = "975dd2843474121025ccaa28c69ff5a77befacbc";
      hash = "sha256-dJs36U1H1N4Pm0vQQwn/jAM6UfqB1dPcU+DgPBChfBM=";
    };
    vendorHash = "sha256-lAmmhM+cmZzyL18UL66Jq2GpFJJ/F97B7/jxhKmdjDE=";
  };
in
{
  # Development tool configurations
  imports = [
    ./direnv.nix
    ./git.nix
    ./personal-identity.nix
    ./rust
    ./ssh.nix
  ];

  home.packages = with pkgs; [
    # Version control & CLI tools
    gh

    # Development utilities
    pkgs-unstable.devenv

    # Shell dev
    shellcheck
    shfmt

    # Languages
    python314
    uv

    # Go development tools
    dockfmt
    errcheck
    gci
    pkgs-unstable.go
    gocode-gomod
    golangci-lint
    golangci-lint-langserver
    gomodifytags
    gopls
    gore
    gotests
    gotestsum
    gotools
    go-tools
    unconvert
  ];
}
