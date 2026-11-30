{
  config,
  self,
  ...
}: let
  inherit (config.nest) user;
  inherit (self) outputs;
in {
  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    warn-dirty = false;
    keep-going = true;
    allowed-users = [user.name];
    trusted-users = ["root" user.name];

    extra-substituters = [
      "https://nix-community.cachix.org"
      # "https://attic.raccoon-gourami.ts.net/cache"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      # "cache:3BgADAyLxsa1onjnva0Tn8EoY4ViK943dqepreJ2Tiw="
    ];
  };

  nixpkgs = {
    overlays = [outputs.overlays.additions];
    config.allowUnfree = true;
  };
}
