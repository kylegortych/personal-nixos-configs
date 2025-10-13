# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ inputs, config, pkgs, lib, ... }: {
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      #./dotfiles/logrotate.nix
      #./dotfiles/sddmTheme.nix
      ./dotfiles/fish.nix
      ./dotfiles/starship.nix
      ./dotfiles/virt.nix
      ./dotfiles/journald.nix
      ./dotfiles/networking.nix
      ./dotfiles/clam.nix
      ./dotfiles/fonts.nix
      ./dotfiles/neovim.nix
    ];

  #nix settings
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.auto-optimise-store = true;

  hardware.system76.enableAll = true;
  hardware.bluetooth.enable = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  #boot
  boot.consoleLogLevel = 3;
  boot.initrd.verbose = false;

  boot.plymouth = {
    enable = true;
    theme = "unrap";
    themePackages = with pkgs; [
      (adi1090x-plymouth-themes.override { selected_themes = [ "unrap" ]; })
    ];
  };

  # Bootloader
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = null;
  boot.loader.grub = {
    enable = true; 
    efiSupport = true;
    devices = [ "nodev" ];
    timeoutStyle = "menu";
  };
  
  boot.loader.grub2-theme = {
    enable = true;
    theme = "vimix";
    footer = true;
    #customResolution = "1600x900"; # optional
  };

  # kernel black listed modules
  boot.blacklistedKernelModules = [ "dccp" "sctp" "rds" "tipc" "firewire-core" ];

  #kernel modules
  boot.kernelModules = [ 
    "kvm" 
    "kvm_amd" 
    "usb_storage" 
    "xhci_pci"  # USB 3.x controller
    "ehci_pci"  # USB 2.0 controller
    "ohci_pci"  # legacy USB 1.x
    "uas"       # USB Attached SCSI (often used for external drives)
    "bpf"
  ];

  # Use dbus-broker for improved security
  services.dbus.implementation = "broker";

  # needed for mounting drives
  services.udisks2.enable = true;
  services.gvfs.enable = true;
  services.devmon.enable = true;
 
  # Boot Kernel Latest
  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.kernelParams = [
    # preformance
    "sched_bore=1"
    "transparent_hugepage=madvise"

    # security
    # Memory & Execution Protections
    "slab_nomerge"              # Prevent merging slab caches (memory safety)
    "init_on_alloc=1"           # Zero memory on allocation
    #"init_on_free=1"            # Zero memory on free - can cause issues with wifi
    "page_alloc.shuffle=1"       # Randomize page allocation order
    "page_poison=1"             # Detect use-after-free bugs (minor perf hit)
    "noexec=on"                  # Enforce noexec mount option
    "kaslr"                      # Kernel Address Space Layout Randomization
    "randomize_kstack_offset=on" # Add entropy to kernel stack offset

    # Kernel Hardening
    "vsyscall=none"        # Disable legacy syscall interface
    "module.sig_enforce=1" # Require signed kernel modules
    "debugfs=off"          # Disable potentially risky debug interface
    "lockdown=integrity"   # Block root from accessing kernel memory (safe for dev use)

    # Spectre/Meltdown & Side-channel Mitigations
    "pti=on"
    "spec_store_bypass_disable=auto" # Spectre v4
    "tsx=off"                        # Disable Intel TSX (safe no-op on AMD)
    "l1tf=full"                      # L1TF mitigation (for completeness, mostly Intel)
    #"mce=0"                          # Disable Machine Check Exception (optional)
    "iommu=force"                    # Force IOMMU for DMA protection (requires firmware support)

    # Panic settings
    "oops=panic"
    "panic=10"

    # Misc
    "quiet"
    
    # Compatibility for browsers
    "seccomp=1"
    
    # boot customization
    "splash"
    "udev.log_priority=3"
    "loglevel=3"
  ];

  boot.kernel.sysctl = {
    # Restrict kernel pointers and logs
    "kernel.kptr_restrict" = 2;
    "kernel.dmesg_restrict" = 1;
    "kernel.yama.ptrace_scope" = 1;
    "kernel.perf_event_paranoid" = 3;

    # Namespaces
    "kernel.unprivileged_userns_clone" = 1;

    # Network hardening
    "net.ipv4.conf.all.rp_filter" = 1;
    "net.ipv4.conf.default.rp_filter" = 1;
    "net.ipv4.conf.all.accept_source_route" = 0;
    "net.ipv6.conf.all.accept_source_route" = 0;
    "net.ipv4.conf.all.accept_redirects" = 0;
    "net.ipv6.conf.all.accept_redirects" = 0;
    "net.ipv4.conf.all.secure_redirects" = 0;
    "net.ipv4.icmp_echo_ignore_broadcasts" = 1;
    "net.ipv4.icmp_ignore_bogus_error_responses" = 1;

    # eBPF settings for Falco
    "kernel.bpf_stats_enabled" = 1;
    "net.core.bpf_jit_kallsyms" = 1;
    "net.core.bpf_jit_enable" = 1;
    "net.core.bpf_jit_harden" = 2;
    "kernel.unprivileged_bpf_disabled" = 0;

    # Filesystem protections
    "fs.protected_symlinks" = 1;
    "fs.protected_hardlinks" = 1;
    "fs.protected_fifos" = 2;
    "fs.protected_regular" = 2;

    # ASLR tuning (max entropy for mmap)
    "vm.mmap_rnd_bits" = 32;          # Adjust depending on your CPU arch
    "vm.mmap_rnd_compat_bits" = 16;

    # IPC hardening
    "kernel.shm_rmid_forced" = 1;     # Auto-cleanup shared memory

    # Core dump protection
    "fs.suid_dumpable" = 0;                # Disable core dumps for SUID binaries
    "kernel.core_uses_pid" = 1;            # Add PID to core dump name
    "kernel.randomize_va_space" = 2;       # Enable full ASLR
    "kernel.core_pattern" = "|/bin/false"; # Discard all core dumps
  };

  security.chromiumSuidSandbox.enable = true;

  security.sudo.execWheelOnly = true;

  security.pam.loginLimits = [
    { domain = "*"; type = "hard"; item = "core"; value = "0"; }
  ];

  #security.lockKernelModules = true;

  # systemd
  systemd.coredump.enable = false;
  #systemd.services.NetworkManager-wait-online.enable = false;
  #systemd.services.systemd-udev-settle.enable = false;
  systemd.services.network-setup.enable = false;

  systemd.services.systemd-rfkill = {
    serviceConfig = {
      ProtectSystem = "strict";
      ProtectHome = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
      ProtectClock = true;
      ProtectProc = "invisible";
      ProcSubset = "pid";
      PrivateTmp = true;
      MemoryDenyWriteExecute = true;
      NoNewPrivileges = true;
      LockPersonality = true;
      RestrictRealtime = true;
      SystemCallArchitectures = "native";
      UMask = "0077";
      IPAddressDeny = "any";
      ProtectKernelLogs = true;
      RestrictSUIDSGID = true;
      PrivateUsers = true;
      RemoveIPC = true;
      PrivateDevices = true;
      ReadOnlyPaths = [ "/" ];
      InaccessiblePaths = [ "/boot" "/home" "/root" "/srv" ];
      CapabilityBoundingSet = [ "" ];
    };
  };

  systemd.services.systemd-journald = {
    serviceConfig = {
      UMask = "0077";
      PrivateNetwork = true;
      ProtectHostname = true;
      ProtectKernelModules = true;
      ProtectClock = true;
      ProtectKernelTunables = true;
      SystemCallFilter = "~@mount @debug";
      RestrictAddressFamilies = "AF_UNIX";
      ProtectKernelLogs = true;
      RestrictSUIDSGID = true;
      RemoveIPC = true;
      PrivateUsers = true;
    };
  };

  # Workaround for plasmashell not restarting after sleep
  systemd.user.services.plasmashell = {
    serviceConfig = {
      RemoveIPC = false;
      PrivateUsers = false;
      ProtectKernelTunables = false;
      ProtectKernelModules = false;
      ProtectClock = false;
      ProtectControlGroups = false;
      MemoryDenyWriteExecute = false;
      PrivateTmp = false;
    };
  };

  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;

  # Enable the X11 windowing system.
  services.xserver.enable = true;
  services.xserver.xkb.layout = "us";
  services.xserver.xkb.variant = "";

  # not needed due to system76 module
  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  #sound.enable = true;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Set your time zone.
  services.automatic-timezoned.enable = true;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  environment.sessionVariables = {
    EDITOR = "nvim";
    #SAL_USE_VCLPLUGIN = "kf5";
  };

  # Setup keyfile
  boot.initrd.secrets = {
    "/crypto_keyfile.bin" = null;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.userName = {
    isNormalUser = true;
    description = "description of user";
    extraGroups = [ 
      "networkmanager" 
      "wheel" 
      "adm" 
      "kvm"
      "storage"
      "plugdev"
    ];
    shell = pkgs.fish;
    packages = with pkgs; [ 
      #packagnames
    ];
  };

  home-manager.users.userName = { pkgs, ... }: {
    imports = [ 
      #./dotfiles/chrome.nix
      #./dotfiles/librewolf.nix
      ./dotfiles/doom.nix
      ./dotfiles/wezterm.nix
      ./dotfiles/yazi.nix
    ];
    home.stateVersion = "23.11";

    programs.git = {
      enable = true;
      #credential.helper=blank
      userName = "";
      userEmail = "";
    };

    programs.emacs = {
      enable = true;
      package = pkgs.emacs30-pgtk;
      extraPackages = epkgs: [
        epkgs.xwidgets-reuse
        #epkgs.klere-theme
      ];
    };

    home.packages = with pkgs; [
      #gui
      google-chrome
      librewolf
      geogebra6
      thunderbird
      gimp
      obs-studio
      bitwarden
      kdePackages.kdenlive
      mpv
      freecad
      kicad-small
      logisim-evolution
      insomnia
      blender-hip
      zoom-us
      wezterm
      isoimagewriter

      #libreoffice
      libreoffice-fresh

      #libreoffice-qt6

      #(symlinkJoin {
      #  name = "libreoffice-qt6-wrapped";
      #  paths = [ libreoffice-qt6 ];
      #  buildInputs = [ makeWrapper ];
      #  postBuild = ''
      #    wrapProgram $out/bin/libreoffice \
      #      --set SAL_USE_VCLPLUGIN kf5 \
      #      --set QT_QPA_PLATFORM xcb
      #  '';
      #})
      hunspell
      hunspellDicts.en_US

      #emacs
      ispell
      #emacs29-gtk3
      #emacsPackages.xwidgets-reuse
      pandoc

      # cli
      age
      sops
      wl-clipboard
      xclip
      calcurse
      yazi
      btop
      ripgrep
      figlet
      ffmpeg-full
      neofetch
      ghostscript
      parallel
      file
      xdg-ninja
      screenkey

      # MathLab
      (octave.withPackages (ps: with ps; [ symbolic ]))

      # prj depens
      newt
      qemu
      #qemu depens
      OVMF
      seabios

      git-filter-repo
      # extract archive types
      unrar
      p7zip
      wkhtmltopdf
      ethtool
      logrotate
      jq
      
      # security
      lynis

      # lang & runtimes
      arduino-cli
      verilog
      #gnu-cobol

      # golang
      go
      delve

      #rust
      rustup
      #rust depens 
      cmake

      #jetbrains.idea-community-bin

      #inteliji idea dependency
      graphviz
      plantuml

      #gradle_7
      maven
      gradle

      #python
      (python312.withPackages(ps: with ps; [
           debugpy
           tabulate
           ipython
           matplotlib
           statsmodels
           pytz
           datetime
           dateutils
           ptpython
           pandas 
           scipy
           (buildPythonPackage rec {
             pname = "introcs";
             version = "1.3.1";
             pyproject = true;

             src = fetchPypi {
               inherit pname version;
               sha256 = "4e64c27143acdda118417c04aa13bc3c5eeb1ab8ae9679db8056d00009427bf6";
             };

             doCheck = false;

             propagatedBuildInputs = [
               numpy
               pillow
               setuptools
             ];
           })
      ]))

      #lua
      lua

      #latex
      texliveFull

      #nodejs
      nodejs_20

      typescript # depens for JS lsp

      # C, C++, etc.
      gcc15
      lldb_18
      gdb

      # -- LSP Servers --
      llvmPackages_21.clang-tools # C, C++
      # rust-analyzer             # Rust lsp via rustup
      lua-language-server         # Lua
      pyright                     # Python
      jdt-language-server         # Java
      typescript-language-server  # JavaScript
      gopls                       # golang
      nixd                        # Nix
      texlab                      # LaTeX

      #(buildNpmPackage rec {
      #  pname = "dynamodb-admin";
      #  version = "4.6.1";
      #  src = fetchFromGitHub {
      #    owner = "aaronshaf";
      #    repo = "dynamodb-admin";
      #    rev = "v4.6.1";
      #    sha256 = "0bf25dxkdlrkihs5fn0bvrz93wibvw0m0mm4gybipiyck2c1fdxy";
      #  };
      #})

      # krohnkite
      kdePackages.krohnkite

      gnumake
      zip

      #kenzie
      #awscli2
      #aws-sam-cli

      # MS Azure
      #azure-cli



      #texlive.combined.scheme-full
      #texliveMinimal

      #hyprland
      #hyprpaper
      #bemenu
    ];
  };

  programs.fish.enable = true;

  programs.steam.enable = true;

  programs.kdeconnect.enable = true;

  programs.java = {
    enable = true;
    package = pkgs.jdk;
  };

  #programs.nix-ld.enable = true;

  #services.fail2ban = {
  #  enable = true;
  #};

  #vpn

  programs.firejail.enable = true;

  programs.gnupg.agent = {
    enable = true;
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget

  environment.systemPackages = with pkgs; [

  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };


  # List services that you want to enable:
  services.fwupd.enable = true;

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?
}
