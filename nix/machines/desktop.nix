{    config, pkgs, lib, inputs, ... }:
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 1;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  #networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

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
    extraGroups = [ "networkmanager" "wheel" "adbusers"];
    packages = with pkgs; [];
  };



  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # nix
    home-manager

    quickshell
    libnotify

    # apps
    alacritty
    zed-editor
    #kitty
    obsidian
    zathura
    anki
    libxshmfence # needed for anki
    fuzzel
    swaylock
    btop
    ripgrep
    file
    mpv
    ffmpeg-full
    pomodoro-gtk
    pinta
    vscode

    vlc

    swaynotificationcenter

    # taking screenshots shouldn't be this invovled
    grim
    slurp # eww gross
    satty

    #DE stuff
    kdePackages.dolphin
    kdePackages.gwenview
    wl-clipboard
    
    # terminal file manager + dep for showing images in child windows (necessary because I use alacritty)
    yazi
    ueberzugpp

    # image viewer
    imv


    # display manager
    ly

    # de
    hyprpaper
    hyprpicker
    waybar
    wofi
  
    # dev TODO move to dev flakes ?
    rustup
    clang
    libcxx
    libX11
    gcc
    libgcc

    haguichi

    # utils
    cmake
    gnumake
    pipenv
    python3
    nodejs
    git
    nasm
    libguestfs-with-appliance
    grub2
    unzip
    linux-manual man-pages man-pages-posix
    # virtualization
    qemu
    virtualbox
  ];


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

  programs.steam = {
    enable = true;
  };

  programs.waybar = {
    enable = true;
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

  programs.fzf = {
    keybindings = true;
    fuzzyCompletion = true;
  };

  # android things
  # programs.adb.enable = true;

  stylix = {
    enable = true;
    image = ../../wallpaper/buddha.jpg;
    polarity = "dark";
  };


  fonts.packages = [ ] ++ builtins.filter lib.attrsets.isDerivation (builtins.attrValues pkgs.nerd-fonts);

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;


  programs.firefox = {
    enable = true;
    policies = {
        Extensions = {
          Locked = [ "leechblockng@proginosko.com" ];
        };
    };
  };


  services.tailscale = {
    enable = true;
  };

  #services.resolved.enable = false;

  services.logmein-hamachi.enable = true;



  networking.extraHosts =
    ''
    '';
  networking = {
    nameservers = [ "1.1.1.3" "1.0.0.3" ];  # Cloudflare DNS servers
    #resolvconf.enable = false;  # Disable resolvconf
    #dhcpcd.extraConfig = "nohook resolv.conf";  # Prevent dhcpcd from updating resolv.conf
    };

  networking.networkmanager = {
        dns = "none";  # Prevent NetworkManager from managing DNS
  };





  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?

}
