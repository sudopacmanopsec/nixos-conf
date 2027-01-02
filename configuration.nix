{
  config,
  lib,
  pkgs,
  ...
}: let
  nstvConfig = (pkgs.formats.json {}).generate "nix-search-tv-config.json" {
    indexes = [
      "nixpkgs"
      "nixos"
      "nur"
    ];
    update_interval = "168h";
    enable_waiting_message = true;
  };

  ns = pkgs.writeShellApplication {
    name = "ns";
    runtimeInputs = with pkgs; [
      fzf
      nix-search-tv
    ];
    text = ''
      export NIX_SEARCH_TV_CONFIG="${nstvConfig}"
      ${builtins.readFile "${pkgs.nix-search-tv.src}/nixpkgs.sh"}
    '';
  };
in {
  imports = [
    ./hardware-configuration.nix
  ];

  boot.loader = {
    systemd-boot = {
      enable = true;
      editor = false;
    };

    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
  };

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  services.xserver.windowManager.dwm = {
    enable = true;
    package = pkgs.dwm.overrideAttrs {
      src = ./config/dwm;
    };
  };

  services.xserver = {
    enable = true;
    xkb.layout = "gb";
    autoRepeatDelay = 200;
    autoRepeatInterval = 35;
    displayManager.startx.enable = true;
  };

  services.libinput.enable = true;

  time.timeZone = "Europe/London";

  console.useXkbConfig = true;

  security.sudo.enable = false;
  security.doas = {
    enable = true;
    extraRules = [
      {
        groups = ["wheel"];
        keepEnv = true;
        persist = true;
        setEnv = [
          "HOME=/root"
          "XDG_CACHE_HOME=/root/.cache"
        ];
      }
    ];
  };

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    gtk3
    glib
    libGL
    libpulseaudio
    alsa-lib
    dbus
    nss
    nspr
    fontconfig
    freetype
    libx11
    libxcb
    libxext
    libxrender
    libxt
    libxrandr
    libxcomposite
    libxcursor
    libxi
    libxdamage
    libxfixes
    libxinerama
    libxscrnsaver
    libxshmfence
  ];

  services.pipewire = {
    enable = true;

    alsa.enable = true;
    alsa.support32Bit = true;

    pulse.enable = true;

    wireplumber.enable = true;
  };

  security.rtkit.enable = true;

  services.pulseaudio.enable = false;

  users.users.haadi = {
    isNormalUser = true;
    extraGroups = ["wheel" "libvirtd"];
    packages = with pkgs; [
      tree
    ];
  };

  programs.firefox.enable = true;

  services.flatpak.enable = true;

  fonts.packages = with pkgs; [
    nerd-fonts.iosevka
    nerd-fonts.jetbrains-mono
  ];

  # Enable libvirtd and Virtual Machine Manager
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  programs.gdk-pixbuf.modulePackages = [pkgs.librsvg];

  nix.settings.experimental-features = ["nix-command" "flakes"];

  environment.systemPackages = with pkgs; [
    # Package finder
    ns

    # compiling
    samurai
    muon

    # xorg
    pkg-config
    libX11
    libXinerama
    libXft
    freetype
    fontconfig
    libXinerama
    xinit

    # Editor
    neovim
    emacs-pgtk

    # stuff
    ripgrep
    fd
    man-db
    playerctl

    # terminals
    alacritty

    # Nix
    nixd
    nil
    nixfmt
    statix
    deadnix
    alejandra

    # Zig
    zig
    zls

    # Lua
    lua-language-server

    # C / C++
    clang
    clang-tools
    gcc
    gnumake
    cmake
    ninja
    pkg-config

    # treesitter
    tree-sitter
    tree-sitter-grammars.tree-sitter-c
    tree-sitter-grammars.tree-sitter-cpp
    tree-sitter-grammars.tree-sitter-python
    tree-sitter-grammars.tree-sitter-go
    tree-sitter-grammars.tree-sitter-rust
    tree-sitter-grammars.tree-sitter-json
    tree-sitter-grammars.tree-sitter-bash
    tree-sitter-grammars.tree-sitter-lua

    # LLVM toolchain
    llvmPackages.llvm
    llvmPackages.clang
    llvmPackages.clang-tools
    llvmPackages.lld
    llvmPackages.lldb

    # C / C++ libraries and debugging
    gdb
    valgrind

    # Build utilities
    git
    gh
    wget
    curl
    unzip
    zip
    gnum4
    autoconf
    automake
    libtool

    # System stuff
    efibootmgr
    brightnessctl

    # Qemu
    qemu_kvm
    virt-viewer
    spice
    spice-gtk
    spice-protocol
    virtio-win
    win-spice

    # extra
    ispell
    hunspell
    pandoc

    # Documentation
    man-pages
    man-pages-posix
  ];

  programs.dconf.enable = true;

  # zsh
  programs.zsh = {
    enable = true;
    enableCompletion = true;

    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    interactiveShellInit = ''
      source ${pkgs.zsh-history-substring-search}/share/zsh-history-substring-search/zsh-history-substring-search.zsh

      bindkey '^[[A' history-substring-search-up
      bindkey '^[[B' history-substring-search-down

      source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
    '';
  };

  programs.fzf = {
    keybindings = true;
    fuzzyCompletion = true;
  };

  environment.pathsToLink = ["/share/zsh"];
  users.users.haadi.shell = pkgs.zsh;

  # Drivers & Hardware (HP EliteBook 835 G8 - AMD Ryzen 5000 / Radeon iGPU)
  nixpkgs.config.allowUnfree = true;

  nixpkgs.overlays = [
    (final: prev: {
      nur =
        import (builtins.fetchTarball {
          url = "https://github.com/nix-community/NUR/archive/main.tar.gz";
        }) {
          inherit pkgs;
        };
    })
  ];

  hardware.cpu.amd.updateMicrocode = true;
  boot.kernelParams = ["amd_pstate=active"];
  boot.initrd.kernelModules = ["amdgpu"];

  # Enables OpenGL, Mesa/GLVND, and Vulkan loaders (64-bit + 32-bit for gaming/Wine)
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      libva-vdpau-driver
      libvdpau-va-gl
    ];
  };

  # Keep touchpad enabled with tap-to-click
  # Ignore touchscreen input only (leaves touchpad active)
  services.udev.extraRules = ''
    ENV{ID_INPUT_TOUCHSCREEN}=="1", ENV{LIBINPUT_IGNORE_DEVICE}="1"
  '';

  services.xserver.videoDrivers = ["amdgpu"];

  # Laptop power management, Bluetooth & backlight control
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  documentation = {
    enable = true;
    man = {
      enable = true;
      generateCaches = true; # Required for `whatis` and `apropos`
    };
  };

  # Base
  # Strip default CLI bloat (nano, perl, rsync, strace, etc.)
  environment.defaultPackages = lib.mkForce [];

  # Compress RAM instead of hitting disk swap (gives ~50% extra effective RAM)
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  # Cap systemd journal RAM usage (defaults to up to 10% of total RAM in /run/log/journal)
  services.journald.settings.Journal = {
    SystemMaxUse = "50M";
    RuntimeMaxUse = "20M";
  };

  # Disable unused background services & documentation caches
  services.fwupd.enable = false;
  services.accounts-daemon.enable = false;

  # Prevent Nix evaluation/builds from spiking RAM
  nix.settings = {
    max-jobs = 2;
    cores = 0;
    auto-optimise-store = true;
  };

  system.stateVersion = "26.05"; # Did you read the comment?
}
