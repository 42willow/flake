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
  home.packages =
    with pkgs;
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
          unstable.alejandra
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
          keepassxc
          localsend
          mpv
          openscad
          playerctl
          prismlauncher
          tor-browser
          vesktop
          wl-clipboard
          unstable.luciole
          unstable.obsidian
          # blanket
          # darktable
          # drawio
          # ganttproject-bin
          # hexchat
          # inkscape
          # libreoffice
          # logseq
          # peaclock
          # polkit_gnome
          # popsicle
          # qalculate-qt
          # qbittorrent
          # unstable.cura-appimage
          # unstable.veracrypt
        ])
      ];
}
