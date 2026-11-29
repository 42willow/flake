{
  lib,
  config,
  osConfig,
  ...
}: let
  inherit (lib) mkDefault;
  inherit (osConfig) nest;
in {
  programs.git = {
    lfs.enable = mkDefault (!nest.profiles.headless.enable);

    settings = {
      user = {
        name = "willow";
        email = "42willow" + "@" + "pm.me";
        signingkey = config.sops.secrets.keys-ssh.path;
      };

      alias = {
        co = "checkout";
        br = "branch";
        ci = "commit";
        st = "status";
        aa = "add";
        aliases = "config --get-regexp '^alias\\.'";
      };

      init.defaultBranch = "main";
      credential.helper = "store";

      pull = {
        rebase = true;
        ff = "only";
      };
      push = {
        autoSetupRemote = true;
      };
      rebase = {
        autoSquash = true;
        autoStash = true;
      };
      merge = {
        ff = "only";
      };

      # prevent data corruption
      transfer.fsckObjects = true;
      fetch.fsckObjects = true;
      receive.fsckObjects = true;

      # commit signing
      commit.gpgsign = true;
      gpg.format = "ssh";
      gpg.ssh.allowedSignersFile = "${config.home.homeDirectory}/.ssh/allowed_signers";
    };

    ignores = [
      ".direnv"
      "node_modules"
      ".DS_Store"
    ];
  };
}
