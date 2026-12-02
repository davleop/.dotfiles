{ config, pkgs, lib, claude-code-pkg, ... }:
let
  gef = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/hugsy/gef/main/gef.py";
    sha256 = "sha256-BM3+lh8ekVGTPTLPa1SNnmp2oa74snwCDFdbjUJk7SA=";
  };
in
{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "david";
  home.homeDirectory = "/home/david";
  # Installing some stuff for editor/shell
  home.packages = [
    pkgs.i3lock
    pkgs.oh-my-zsh
    pkgs.gcc
    pkgs.pkg-config
    pkgs.tree-sitter
    pkgs.nodejs
    pkgs.prismlauncher
    pkgs.signal-desktop
    pkgs.playerctl
    pkgs.gdb
    claude-code-pkg
    pkgs.poppler-utils
  ];

  # Define an X cursor theme so apps (notably Chrome) stop falling back to the
  # oversized built-in X11 core cursor.
  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  };
  # Configure zsh
  programs.zsh = {
    enable = true;
    shellAliases = {
      nrs = "sudo nixos-rebuild switch --flake .";
      hms = "nix run home-manager/master -- switch -b backup --flake .";
      nd = "nix develop";
      ndi = "nix develop --impure";
      flake-update = "pushd $HOME/.dotfiles ; nix flake update ; popd";
      vi = "nvim";
      cls = "clear";
      apt = "sudo apt";
      gh = "history | grep";
      myip = "curl http://ipecho.net/plain; echo";
      zsrc = "source ~/.zshrc";
      vip = "vi -p";
      todo = "find . -maxdepth 6 -type f  -exec grep --color=auto  -Hn \"TODO\" {} \\;";
      signout = "qtile cmd-obj -o cmd -f shutdown";
      cat = "bat";
    };
    autosuggestion.enable = true;
    enableCompletion = true;
  };
  programs.zsh.plugins = [
    {
      name = "pure";
      src = pkgs.fetchFromGitHub {
        owner = "sindresorhus";
        repo = "pure";
        rev = "v1.23.0";
        sha256 = "1jcb5cg1539iy89vm9d59g8lnp3dm0yv88mmlhkp9zwx3bihwr06";
      };
    }
  ];
  programs.zsh.oh-my-zsh = {
    enable = true;
    plugins = [
      "git"
      "ssh"
      "fzf"
      "man"
      "tmux"
    ];
    theme = "";
  };
  # Configure tmux
  programs.tmux.enable = true;
  home.activation.ohMyTmux = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    # Clone upstream repo if missing
    if [ ! -d "$HOME/.tmux" ]; then
      ${lib.getExe pkgs.git} clone --single-branch https://github.com/gpakosz/.tmux.git ~/.tmux
    fi
    # Link main config into home
    ln -sfn ~/.tmux/.tmux.conf ~/.tmux.conf
    # Copy local overrides template
  '';
  # Setup OBS
  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-backgroundremoval
      obs-pipewire-audio-capture
    ];
  };
  
  # Home Manager is pretty good at managing dotfiles.
  home.file = {
    ".config/qtile".source = ./qtile;
    ".config/alacritty".source = ./alacritty;
    ".config/flameshot".source = ./flameshot;
    ".config/nvim" = {
      source = ./nvim;
      recursive = true;
    };
    ".tmux.conf.local".source = ./tmux.conf.local;
    ".gdbinit".text = ''
      source ${gef}
    '';
  };
  home.sessionVariables = {
    EDITOR = "nvim";
  };

  services.screen-locker = {
    enable = true;
    inactiveInterval = 20; # minutes of inactivity before it locks
    lockCmd = "${pkgs.i3lock}/bin/i3lock -c 1d2021";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
  home.stateVersion = "24.11";
}
