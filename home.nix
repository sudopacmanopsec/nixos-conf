{
  config,
  pkgs,
  ...
}: {
  home.username = "haadi";
  home.homeDirectory = "/home/haadi";
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    # X11 utilities
    xrandr
    xset
    xsetroot
    xprop
    xinput
    xrdb
    xev
    xwininfo
    xkill
    xauth

    # Desktop utilities
    feh
    arandr
    maim
    xclip
    xsel

    # Misc
    foot
    waybar
    dunst
    wl-clipboard
    grim
    slurp
    swaybg
    cliphist
    jq
    rofimoji
    rofi
    steam
    discord
    fetch
    fastfetch
    prismlauncher
    tmux
    gh
    btop
    pavucontrol
    libnotify
    i2p

    # Thunar
    thunar
    thunar-volman
    thunar-archive-plugin
    thunar-media-tags-plugin

    # GTK / XFCE utilities
    xfconf
    libxfce4util
    libxfce4ui

    # File operations and mounts
    gvfs
    polkit

    # Archive support
    file-roller
    unzip
    zip
    p7zip
    unrar

    # Thumbnail generation
    tumbler
    ffmpegthumbnailer
    freetype
    poppler

    # Networking
    pkgs.samba
    cifs-utils
    sshfs

    # File identification
    shared-mime-info
    fzf
    zsh-completions
    zsh-history-substring-search
    zsh-syntax-highlighting
    zsh-autosuggestions
  ];

  programs.librewolf.enable = true;

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "Colloid-Dark";
      icon-theme = "Papirus-Dark";
    };
  };

  # imports
  home.file.".xinitrc".source = ./config/xinitrc;

  home.file.".local/bin/status" = {
    source = ./config/dwm/dwm-status;
    executable = true;
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 20;
  };

  imports = [
    ./modules/suckless.nix
  ];

  xresources.properties = {
    "Xft.dpi" = 96;
    "Xft.antialias" = 1;
    "Xft.hinting" = 1;
    "Xft.rgba" = "rgb";
    "Xft.hintstyle" = "hintslight";
  };

  gtk = {
    enable = true;

    theme = {
      name = "Colloid-Dark";
      package = pkgs.colloid-gtk-theme.override {
        colorVariants = ["dark"];
        tweaks = ["black"];
      };
    };

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };

    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
    };

    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = true;
    };
  };

  programs.home-manager.enable = true;
}
