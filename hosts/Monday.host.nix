{ config, lib, pkgs, ... }:

{

  # Four GPUs need BIOS Above 4G Decoding on and Re-Size BAR off (see
  # /models/nixos/docs/gpu-results.md); ReBAR on stalls POST at PCI enumeration.

  boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod" ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" =
    {
      device = "tank/locker/os";
      fsType = "zfs";
    };

  fileSystems."/home" =
    {
      device = "tank/locker/home";
      fsType = "zfs";
    };

  fileSystems."/nix" =
    {
      device = "tank/locker/nix";
      fsType = "zfs";
    };

  fileSystems."/models" =
    {
      device = "/dev/disk/by-uuid/c563a6bc-f1e4-4ff5-a3d4-55ab3997341a";
      fsType = "btrfs";
      options = [ "compress=zstd" "noatime" "subvol=@models" ];
    };

  fileSystems."/boot" =
    {
      device = "/dev/disk/by-uuid/D90A-71C8";
      fsType = "vfat";
    };


  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.enableRedistributableFirmware = lib.mkDefault true;

  environment.variables = {
    BROWSER = "brave";
    TERMINAL = "alacritty";
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  nix.settings.max-jobs = 128;
  nix.settings.cores = 32;

  # Remote builder: lets wednesday-builder connect and submit builds.
  users.users.gytis.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGoBzxnwzwRl3Des6RcQqR8+iKHGqBIgZuEqN1qFLxtj wednesday-builder"
  ];
  nix.settings.trusted-users = [ "root" "gytis" ];

  environment.systemPackages = with pkgs; [
    #exodus
    brave
    brightnessctl
    bun
    cargo-llvm-cov
    cargo-mutants
    eog
    gnumake
    just
    paseo-desktop
    pavucontrol
    prismlauncher
    rustup
    uv
    vscode
    xdg-utils # Multiple packages depend on xdg-open at runtime. This includes Discord and JetBrains
  ];

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "both";
  };
  networking.firewall.checkReversePath = "loose";

  environment.shellAliases = {
    vv = "${pkgs.neovim-unwrapped}/bin/nvim";
  };
  #programs.noisetorch.enable = true;


  security.chromiumSuidSandbox.enable = true;
  programs.chromium = {
    # defaultSearchProviderSuggestURL = "https://encrypted.google.com/complete/search?output=chrome&q={searchTerms}";
    # defaultSearchProviderSearchURL = "https://encrypted.google.com/search?q={searchTerms}&{google:RLZ}{google:originalQueryForSuggestion}{google:assistedQueryStats}{google:searchFieldtrialParameter}{google:searchClient}{google:sourceId}{google:instantExtendedEnabledParameter}ie={inputEncoding}";
    # https://chromeenterprise.google/policies
    enable = true;
    homepageLocation = "https://github.com/notifications";

    extraOpts = {
      CloudPrintSubmitEnabled = false;
      EnableMediaRouter = false;
      HideWebStoreIcon = true;
      MetricsReportingEnabled = false;
      NewTabPageLocation = "https://github.com/notifications";
      PasswordManagerEnabled = false;
      RestoreOnStartup = 1; # 5 = Open New Tab Page 1 = Restore the last session 4 = Open a list of URLs
      SpellcheckEnabled = true;
      SpellcheckLanguage = [ "lt" "en-US" ];
      WelcomePageOnOSUpgradeEnabled = false;
    };

  };
}
