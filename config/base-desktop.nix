{ config, pkgs, ... }: {
  imports = [
    ./steam.nix
  ];
  #powerManagement.powertop.enable = true;
  powerManagement.cpuFreqGovernor = "performance";
  console.keyMap = "us";
  i18n.defaultLocale = "en_US.UTF-8";
  nix.settings.auto-optimise-store = false;
  # cudaSupport builds (llama.cpp, sd.cpp, gpu-burn) are not on cache.nixos.org.
  nix.settings.extra-substituters = [ "https://cache.nixos-cuda.org" ];
  nix.settings.extra-trusted-public-keys = [
    "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
  ];
  system.stateVersion = "27.05";
  time.timeZone = "Europe/Vilnius";

  #gytix.cachix.enable = true;
  gytix.cleanHome.enable = true;

  systemd.tmpfiles.rules = [
    "L+ /lib64/ld-linux-x86-64.so.2 - - - - ${pkgs.glibc}/lib64/ld-linux-x86-64.so.2"
  ];

  networking = {
    #firewall.enable = false;
    #firewall.allowedTCPPorts = [ 8080 9090 ];
    firewall.allowPing = false;
    hostId = builtins.substring 0 8
      (builtins.hashString "md5" config.networking.hostName);
    useDHCP = false;
    networkmanager.enable = true;
  };


  services.resolved = {
    enable = true;
    settings.Resolve.DNS = "1.1.1.1 1.0.0.1"; # Cloudflare
  };

  nix.gc = {
    automatic = true;
    options = "--delete-older-than 40d";
    dates = "weekly";
  };


  boot = {
    # Pinned so a nixpkgs bump does not move the kernel under the running system.
    kernelPackages = pkgs.linuxPackages_6_18;
    # Imporved networking
    kernelModules = [ "tcp_bbr" ];
    kernel.sysctl."net.ipv4.tcp_congestion_control" = "bbr";
    kernel.sysctl."net.core.default_qdisc" = "fq";

    kernel.sysctl = {
      "vm.swappiness" = 5;
      "fs.inotify.max_user_watches" = 524288;
    };
    #zfs.enableUnstable = true;
    zfs.forceImportRoot = false;
    #kernelParams = [ "quiet" "loglevel=3" ];
    # Identity-mapped IOMMU: without it the x1-slot GPU faults at driver init
    # and comes up as "GPU failed probe-time init, open returning -EIO".
    kernelParams = [ "iommu=pt" "pcie_aspm=off" "nvme_core.default_ps_max_latency_us=0" ];
    tmp.cleanOnBoot = true;
    loader.systemd-boot.enable = true;
    loader.timeout = 2;
    tmp.useTmpfs = true;
  };

  services = {
    lact.enable = true;
    fwupd.enable = true;
    dbus.packages = with pkgs; [ dconf ];
    zfs.autoSnapshot.enable = true;
    zfs.autoScrub.enable = true;
    openssh.enable = true;
    openssh.settings.PasswordAuthentication = false;
    printing.enable = true;
  };

  # GPU overclocking and inference. gpu-burn only exists in a cudaSupport
  # package set, which is not worth pulling into everything else.
  environment.systemPackages = [
    pkgs.clpeak
    pkgs.python3
    pkgs.pkgsCuda.gpu-burn
    (pkgs.llama-cpp.override { cudaSupport = true; })
    (pkgs.stable-diffusion-cpp.override { cudaSupport = true; })
    pkgs.imagemagick
  ];

  # A wedged GPU leaves nvidia threads in D state, which hangs a normal
  # poweroff; sysrq always works.
  boot.kernel.sysctl."kernel.sysrq" = 1;

  zramSwap.enable = true;

  fonts = {
    enableDefaultPackages = true;
    # Nothing requests a Nerd Font: alacritty sets no font, COSMIC Terminal and
    # zellij use "monospace" (DejaVu Sans Mono), and the ~/.config/zed that
    # wanted RobotoMono Nerd Font belongs to an editor that is not installed.
  };

  services.pipewire = {
    enable = true;
    wireplumber.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.desktopManager.cosmic.enable = true;
  services.displayManager.cosmic-greeter.enable = true;

  # cosmic.nix installs cosmic-reader and orca (screen reader) by default.
  # Between them they pull tesseract language data (1 GiB), mbrola voices
  # (645 MiB), espeak-ng and speech-dispatcher - none of it used here: there is
  # no ~/.config/cosmic/com.system76.CosmicReader, no orca config, and nothing
  # requests speech output. orca also forces services.speechd.enable = true.
  # The rest never wrote a config dir either, and cosmic-term is not the
  # terminal in use (alacritty is), nor cosmic-edit (neovim). cosmic-player is
  # kept: it replaces vlc as the audio/video handler.
  environment.cosmic.excludePackages =
    with pkgs;
    [
      cosmic-reader
      cosmic-term
      cosmic-edit
      cosmic-monitor
      cosmic-viewer
      orca
    ];

  services.speechd.enable = false;

  programs.gnupg.agent.enable = true;

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware = {
    enableRedistributableFirmware = true;
    enableAllFirmware = true;
    nvidia = {
      modesetting.enable = true;
      open = true; # Ampere (GA102/GA106) is supported by the open kernel modules
    };
    graphics = {
      enable =  true;
      enable32Bit = true;
      extraPackages = with pkgs; [
      ];
      extraPackages32 = with pkgs.pkgsi686Linux; [
        mesa
      ];
    };
    cpu.amd.updateMicrocode = true;
    #cpu.intel.updateMicrocode = true;
  };
}
