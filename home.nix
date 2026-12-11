{
  config,
  pkgs,
  ...
}: {
  home.username = "haadi";
  home.homeDirectory = "/home/haadi";
  home.stateVersion = "26.11";

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 20;
  };

  home.packages = with pkgs; [
    # Misc
    foot
    wezterm
    fuzzel
    waybar
    mako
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
    pfetch
    fastfetch
    prismlauncher
    tmux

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

  gtk = {
    enable = true;

    theme = {
      name = "Colloid-Dark";
      package = pkgs.colloid-gtk-theme;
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
