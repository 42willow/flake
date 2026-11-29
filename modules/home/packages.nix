{
  pkgs,
  inputs,
  osConfig,
  lib,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
  inherit (lib) optionals concatLists;
  inherit (osConfig) nest;
in {
  home.packages = with pkgs;
  with inputs;
    concatLists [
      # Shared - GUI
      (optionals nest.profiles.graphical.enable [
        chiri
      ])

      # Shared - CLI (tools)
      [
        tldr
      ]

      # Shared - CLI (dev)
      (optionals nest.profiles.dev.enable [
        alejandra
        cargo
        catppuccin.packages."${pkgs.stdenv.hostPlatform.system}".catwalk
        catppuccin.packages."${pkgs.stdenv.hostPlatform.system}".whiskers
        deadnix
        devenv
        direnv
        gcc # needed for rust-analyzer
        ghc # haskell
        just
        nix-inspect
        rustc
        statix
        typst
        uv
        zig
        # pnpm
      ])

      # NixOS
      (optionals isLinux [
        killall
        nix-output-monitor
      ])

      # NixOS - graphical
      (optionals (nest.profiles.graphical.enable && isLinux) [
        (discord.override {withOpenASAR = true;})
        aseprite
        brightnessctl
        calibre
        ddcutil
        eog
        hexchat
        inkscape
        keepassxc
        libreoffice
        localsend
        mpv
        nautilus
        openscad
        peaclock
        playerctl
        polkit_gnome
        popsicle
        prismlauncher
        qalculate-qt
        qbittorrent
        tor-browser
        vesktop
        wl-clipboard
        unstable.obsidian
        unstable.veracrypt
        unstable.cura-appimage
        # blanket
        # darktable
        # drawio
        # ganttproject-bin
        # logseq
      ])
    ];
}
