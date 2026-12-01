# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, ... }:
let
  elementForced = pkgs.writeShellScriptBin "element-desktop" ''
    exec ${pkgs.element-desktop}/bin/element-desktop --password-store="gnome-libsecret" "$@"
  '';
    pinnedPkgs = import (fetchTarball {
        url = "https://github.com/NixOS/nixpkgs/archive/a3ed7406349a9335cb4c2a71369b697cecd9d351.tar.gz";
        sha256 = "sha256:1qmbd98ywmywsacr7b4b17k7pyvmhmlq1avci92ahwx1frq00g1w";
      }) { system = "x86_64-linux"; config.allowUnfree = true; };
in {
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./rtl8188gu.nix
    ];


  # Configure Flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Use the GRUB 2 boot loader.
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/nvme0n1";
  boot.supportedFilesystems = [ "ntfs" ];

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  # Configure GPU
  hardware.graphics = {
    enable = true;
  };

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;    
    powerManagement.finegrained = false;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
  hardware.nvidia-container-toolkit.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];

  # VirtualiSATION
  virtualisation.vmware.host.enable = true;
  virtualisation.docker = {
    enable = true;
  };

  # Configure Networking
  networking.hostName = "tungsten"; # Define your hostname.
  networking.networkmanager.enable = true;  # Easiest to use and most distros use this by default.
  networking.search = [ "davleop.com" ];
  networking.extraHosts = ''
  '';

  # Set your time zone.
  time.timeZone = "America/New_York";

  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  services.xserver = {
    enable = true;
    windowManager.qtile = {
      enable = true;
      # qtile 0.37 renamed its session file to qtile-generic.desktop, but the
      # package still advertises providedSessions = [ "qtile" ], which fails the
      # displayManager session validation. Point it at the real file name.
      package = pkgs.python3Packages.qtile.overrideAttrs (old: {
        passthru = (old.passthru or { }) // { providedSessions = [ "qtile-generic" ]; };
      });
    };
    displayManager.sessionCommands = ''
      xwallpaper --zoom ~/Pictures/wallpapers/default.png
      xset r rate 200 35 &
      # Keep the system (and network/SSH) running, but let the displays sleep.
      # DPMS: standby/suspend/off all after 600s (10 min).
      xset +dpms
      xset dpms 600 600 600
      xset s 600 600
    '';
  };

  services.picom = {
    enable = true;
    backend = "glx";
    fade = true;
  };

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;  
  security.pam.services.lightdm.enableGnomeKeyring = true;  

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };


  services.ratbagd.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # nixpkgs.config.allowUnfree = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.david = {
    shell = pkgs.zsh;
    isNormalUser = true;
    extraGroups = [ "wheel" "docker" "uucp" "input" "vmware" "kvm" "dialout" "wireshark" "cdrom" ];
    packages = with pkgs; [
      pamixer
      tree
      xclip
      vlc
      fzf
      bat
      tmux
      tmux-xpanes
      ripgrep
      pinnedPkgs.flameshot
      obs-studio
      piper
      zoom-us
      typos-lsp
      typst
      pinnedPkgs.freecad # ifcopenshell fails to compile vs boost 1.91 in current nixpkgs; use pinned build

      prusa-slicer
    ];
  };

  programs.firefox.enable = true;
  programs.zsh.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
  };

  programs.wireshark.enable = true;


  programs.direnv.enable = true;
  programs.direnv.nix-direnv.enable = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    neovim
    alacritty
    btop
    xwallpaper
    pcmanfm
    rofi
    git
    spotify
    discord
    catppuccin-gtk # tokyonight-gtk-theme removed from nixpkgs (GTK2 dep unmaintained); Mocha is the closest dark look
    pfetch
    google-chrome
    pciutils
    usbutils
    libratbag
    docker
    docker-buildx
    docker-compose
    nvidia-container-toolkit
    v4l-utils
    pulseaudio
    libreoffice
    # (blender.override { cudaSupport = true; })
    vmware-workstation
    ghidra
    binwalk
    patchelf
    strace
    ltrace
    binutils
    file
    libsecret
    gnome-keyring
    element-desktop
    elementForced
    pamixer
    htop
    xdotool
    wireshark
    iw
    xorriso
    dvdplusrwtools
    cdrtools
    cdparanoia
    abcde
    ddrescue
    handbrake
    libdvdcss
  ];

  fonts.packages = with pkgs; [
    pkgs.nerd-fonts.fira-code
    pkgs.nerd-fonts.droid-sans-mono
    pkgs.nerd-fonts.hack
    pkgs.nerd-fonts.ubuntu
    pkgs.nerd-fonts.ubuntu-mono
    ubuntu-classic
    font-awesome
    jetbrains-mono
    noto-fonts
    dejavu_fonts
    liberation_ttf
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  programs.i3lock.enable = true;
  programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  services.openssh.settings.X11Forwarding = true;
  services.openssh.settings.AddressFamily = "inet";

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # Automatic garbage collection
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 31d";
  };

  nixpkgs.overlays = [
    (self: super: {
      qtile-unwrapped = super.qtile-unwrapped.overridePythonAttrs (old: {
        dependencies = (old.dependencies or []) ++ (with self.python3Packages; [
          psutil
          dbus-python
        ]);
      });
    })
  ];

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "24.11"; # Did you read the comment?
}

