{ config, lib, pkgs, ... }:

let
  # 990 PRO btrfs. Laid out by hosts/wednesday of the old /models/nixos flake.
  # @models stays where it is; nothing here ever reformats the filesystem.
  disk = "/dev/disk/by-uuid/c563a6bc-f1e4-4ff5-a3d4-55ab3997341a";
  subvol = name: {
    device = disk;
    fsType = "btrfs";
    options = [ "subvol=${name}" "noatime" "compress=zstd" ];
  };
in
{

  boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod" "btrfs" ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = subvol "@";
  fileSystems."/home" = subvol "@home";
  fileSystems."/nix" = subvol "@nix";

  # Whole model blobs, written once and read whole: compression only costs CPU.
  fileSystems."/models" = {
    device = disk;
    fsType = "btrfs";
    options = [ "subvol=@models" "noatime" ];
  };

  fileSystems."/boot" =
    {
      device = "/dev/disk/by-uuid/2FA5-4E43";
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
