# home-manager module for mpd-hykr.
#
# Import it and set the music directory:
#
#   imports = [ ./path/to/mpd-hykr/nix/home-manager.nix ];
#   services.mpd.musicDirectory = "${config.home.homeDirectory}/Music";
#
# It installs the mpd-hykr script with its runtime deps pinned into PATH, runs
# MPD plus the MPRIS bridge, and ties both to the Hyprland session so they come
# up reliably after a reboot.
{ config, lib, pkgs, ... }:

{
  home.file."bin/mpd-hykr" = {
    executable = true;
    source = ../mpd-hykr/.local/bin/mpd-hykr;
  };

  # The script resolves its tools from PATH. Pinning them here means it also
  # works when launched from a minimal environment, e.g. a panel's rightClick
  # running "bash -c" without the session PATH.
  home.packages = with pkgs; [ mpc wofi kitty neovim findutils gnused coreutils ];

  # Headless music daemon; the panel controls it over MPRIS.
  services.mpd = {
    enable = lib.mkDefault true;
    extraConfig = lib.mkDefault ''
      audio_output {
        type "pipewire"
        name "PipeWire Output"
      }
    '';
  };

  # MPRIS bridge so panels and playerctl see MPD as a controllable player.
  services.mpd-mpris.enable = lib.mkDefault true;

  # Home-manager relinks these units during login activation, which happens
  # *after* default.target has already been reached, so a plain
  # "WantedBy=default.target" leaves them enabled-but-not-started after a
  # reboot. hyprland-session.target is started by Hyprland itself (exec-once in
  # hyprland.conf), i.e. after activation, so binding here makes them come up
  # reliably every session.
  systemd.user.services.mpd = {
    Install.WantedBy = lib.mkForce [ "hyprland-session.target" ];
    Unit.After = [ "hyprland-session.target" ];
    Unit.PartOf = [ "hyprland-session.target" ];
  };
  systemd.user.services.mpd-mpris = {
    Install.WantedBy = lib.mkForce [ "hyprland-session.target" ];
    Unit.After = [ "mpd.service" "hyprland-session.target" ];
    Unit.PartOf = [ "hyprland-session.target" ];
  };
}
