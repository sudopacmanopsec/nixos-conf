{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    # Include the results of the hardware scan.
    /etc/nixos/hardware-configuration.nix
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

  boot.kernelParams = ["module_blacklist=rtl8192ee"];

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/London";

  security.sudo.enable = false;

  security.doas = {
    enable = true;
    extraRules = [
      {
        groups = ["wheel"];
        keepEnv = true;
        persist = true;
      }
    ];
  };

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
    extraGroups = ["wheel"];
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

  programs.gdk-pixbuf.modulePackages = [pkgs.librsvg];

  nix.settings.experimental-features = ["nix-command" "flakes"];

  environment.systemPackages = with pkgs; [
    # Editor
    neovim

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

  # Drivers
  # Allow unfree NVIDIA firmware and userspace libraries
  nixpkgs.config.allowUnfree = true;

  # Enables OpenGL, Mesa/GLVND, and Vulkan loaders (64-bit + 32-bit for gaming/Wine)
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Load the NVIDIA driver for Wayland (MangoWM) and XWayland
  services.xserver.videoDrivers = ["nvidia"];

  hardware.nvidia = {
    # Required for Wayland compositors like MangoWM
    modesetting.enable = true;

    # GTX 1660 uses the Turing architecture, which supports NVIDIA's open kernel modules
    open = true;

    # Installs the nvidia-settings GUI utility
    nvidiaSettings = true;

    # Use the stable driver branch matched to your current kernel
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  services.openssh.enable = true;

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
  documentation.enable = false;
  documentation.nixos.enable = false;
  services.udisks2.enable = false; # Disable if you mount drives manually via CLI
  services.fwupd.enable = false; # Disable background firmware update daemon
  services.accounts-daemon.enable = false; # Only needed by GNOME/KDE login screens

  # Prevent Nix evaluation/builds from spiking RAM
  nix.settings = {
    max-jobs = 2;
    cores = 0;
    auto-optimise-store = true;
  };

  system.stateVersion = "26.05"; # Did you read the comment?
}
