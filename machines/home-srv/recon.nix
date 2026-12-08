{
  config,
  nixos-private,
  pkgs,
  recon,
  ...
}:

{
  imports = [ recon.nixosModules.default ];

  age.secrets.recon-password-hash.file = nixos-private.secrets.recon-password-hash;

  services.recon = {
    enable = true;
    # Nixpkgs 26.11 uses system SQLite even with rusqlite's bundled feature.
    package = (pkgs.callPackage "${recon}/nix/package.nix" { }).overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.pkg-config ];
      buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.sqlite ];
    });
    externalUrl = "https://recon.furfaces.net";
    passwordHashFile = config.age.secrets.recon-password-hash.path;
  };
}
