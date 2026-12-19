{    config, pkgs, lib, inputs, ... }:
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./intent-gate.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5; # /boot is only 96M
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 1;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  networking.hostName = "yrnNixDesktop";

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;

  # Enable networking
  networking.networkmanager.enable = true;

  networking.networkmanager.plugins = [
    pkgs.networkmanager-openvpn
  ];

  # Set your time zone.
  time.timeZone = "Europe/Paris";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = with pkgs; [
      fcitx5-mozc
      fcitx5-gtk
    ];
  };

  services.displayManager.ly.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.yrn = {
    isNormalUser = true;
    description = "yrn";
    extraGroups = [ "networkmanager" "wheel" "vboxusers" ];
    packages = with pkgs; [];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    quickshell
    libnotify

    # apps
    alacritty
    zed-editor
    #kitty
    obsidian
    anki
    fuzzel
    swaylock
    btop
    ripgrep
    file
    mpv
    vlc
    ffmpeg-full
    pomodoro-gtk
    pinta
    vscode

    swaynotificationcenter

    # taking screenshots shouldn't be this invovled
    grim
    slurp # eww gross
    satty

    #DE stuff
    kdePackages.dolphin
    kdePackages.gwenview
    wl-clipboard
    networkmanagerapplet
    brightnessctl
    playerctl
    pavucontrol
    pwvucontrol # PipeWire-native mixer (sinks/sources, per-app streams), trying it vs pavucontrol
    overskride  # GTK4 bluetooth manager, trying it vs blueman-manager

    # terminal file manager + dep for showing images in child windows (necessary because I use alacritty)
    yazi
    ueberzugpp

    # image viewer
    imv

    # de
    hyprpaper
    hyprpicker

    # dev (project-specific stuff lives in the flake devShell: nix develop)
    rustup
    gcc
    gnumake
    python3
    nodejs
    git

    # utils
    unzip
    linux-manual man-pages man-pages-posix
    # virtualization
    qemu

    pkgs.shared-mime-info
    (pkgs.zathura.override {
      plugins = [ pkgs.zathuraPkgs.zathura_pdf_mupdf ];
    })
  ];

  programs.appimage.enable = true;
  programs.appimage.binfmt = true;

  #xdg.portal = {
  #enable = true;
  #extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
  #config = {
  #common = {
  #default = [ "hyprland" "gtk" ];
  #};
  #};
  #};

  documentation.man.cache.enable = false;

  programs.nix-ld.enable = true;

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  programs.tmux = {
    enable = true;
    #extraConfig = ''
    #  set-window-option -g mode-keys vi

    #  set -g prefix C-a
    #  unbind C-b


    #  bind -r C-k resize-pane -U
    #  bind -r C-j resize-pane -D
    #  bind -r C-h resize-pane -L
    #  bind -r C-l resize-pane -R

    #  bind-key -n M-k select-pane -U
    #  bind-key -n M-j select-pane -D
    #  bind-key -n M-h select-pane -L
    #  bind-key -n M-l select-pane -R


    #  bind-key -n M-H previous-window
    #  bind-key -n M-L next-window

    #  set -g mouse

    #  set -g default-terminal "tmux-256color"
    #  set -ag terminal-overrides ",xterm-256color:RGB"
    #'';
  };

  programs.neovim = {
    enable = true;
    vimAlias = true;
  };

  users.users.yrn.shell = pkgs.zsh;
  programs.zsh = {
    enable = true;
  };

  virtualisation.virtualbox.host.enable = true;

  stylix = {
    enable = true;
    image = ../../wallpaper/buddha.jpg;
    polarity = "dark";
  };

  fonts.packages = with pkgs.nerd-fonts; [
    jetbrains-mono
    fira-code
    symbols-only
  ];

  # laptop
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  zramSwap.enable = true;

  programs.firefox = {
    enable = true;
  };

  xdg.mime = {
    enable = true;
    defaultApplications = {
      "video/mp4" = "vlc.desktop";
      "video/x-matroska" = "vlc.desktop";
      "video/webm" = "vlc.desktop";
      "video/x-msvideo" = "vlc.desktop";
      "audio/mpeg" = "vlc.desktop";
      "audio/flac" = "vlc.desktop";
      "audio/ogg" = "vlc.desktop";
    };
  };

  # Force-installs the Intent Gate extension (can't be disabled or removed
  # from Firefox) and blocks the same sites in Chromium-based browsers.
  # To update: replace the .xpi with a newly signed one and rebuild.
  intentGate = {
    enable = true;
    xpi = ./intent-gate-0.2.0.xpi;
  };

  services.tailscale = {
    enable = true;
  };

  services.tinyproxy = {
    enable = true;
    settings = {
      Listen = "100.118.18.79";   # this machine's tailscale IP only
      Port = 8888;
      Allow = "100.68.9.15";      # the VPS; every other client is denied
      ConnectPort = 443;          # HTTPS tunnels to 443 only
      DisableViaHeader = true;    # don't advertise the proxy to the site
      MaxClients = 10;
      FilterType = "ere";
      FilterDefaultDeny = true;   # the filter file is an allowlist
      Filter = pkgs.writeText "tinyproxy-allowlist" ''
        ^(www\.)?bruegel\.org$
        ^www\.iiss\.org$
      '';
    };
  };

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.graphics.enable = true;
  hardware.nvidia = {
    open = true;                     # fine for Turing
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    dynamicBoost.enable = true;
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;
      intelBusId = "PCI:0:2:0";      # from lspci, converted to decimal
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # The tailscale IP doesn't exist until tailscaled is up, so binding can
  # fail at boot; keep retrying instead of giving up after 5 attempts.
  systemd.services.tinyproxy = {
    after = [ "tailscaled.service" ];
    wants = [ "tailscaled.service" ];
    startLimitIntervalSec = 0;
    serviceConfig.Restart = lib.mkForce "always";
    serviceConfig.RestartSec = 5;
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8888 ];

  # resolved lets tailscale MagicDNS work; 1.1.1.3 is Cloudflare's family (filtering) resolver
  services.resolved.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?

}
