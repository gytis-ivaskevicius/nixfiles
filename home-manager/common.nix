{ pkgs, lib, config, ... }:

with lib;
with pkgs;
let
  browser = [ "brave-browser.desktop" ];
  associations = {
    "text/html" = browser;
    "x-scheme-handler/http" = browser;
    "x-scheme-handler/https" = browser;
    "x-scheme-handler/ftp" = browser;
    "x-scheme-handler/chrome" = browser;
    "x-scheme-handler/about" = browser;
    "x-scheme-handler/unknown" = browser;
    "application/x-extension-htm" = browser;
    "application/x-extension-html" = browser;
    "application/x-extension-shtml" = browser;
    "application/xhtml+xml" = browser;
    "application/x-extension-xhtml" = browser;
    "application/x-extension-xht" = browser;
    "image/*" = "org.gnome.eog.desktop";

    #"text/*" = [ "emacs.desktop" ];
    "audio/*" = [ "com.system76.CosmicPlayer.desktop" ];
    "video/*" = [ "com.system76.CosmicPlayer.desktop" ];
    #"image/*" = [ "ahoviewer.desktop" ];
    #"text/calendar" = [ "thunderbird.desktop" ]; # ".ics"  iCalendar format
    "application/json" = browser; # ".json"  JSON format
    "application/pdf" = browser; # ".pdf"  Adobe Portable Document Format (PDF)
  };
in
{
  home.stateVersion = "27.05";
  home.keyboard.options = [ "terminate:ctrl_alt_bksp" "caps:escape" "altwin:swap_alt_win" ];


  home.sessionVariables = {
    BROWSER = "brave";
    TERMINAL = "alacritty";
    NIXPKGS_ALLOW_UNFREE = 1;
    NIXPKGS_ALLOW_BROKEN = 1;
    # Keep bun's global root aligned with the active pi install
    # (~/.cache/.bun) so `pi update --self` can detect and update it.
    BUN_INSTALL = "${config.home.homeDirectory}/.cache/.bun";
  };

  # bun's global bin (sg, agent-browser) lives here; without this it is only on
  # the PATH of an interactive zsh (~/.zshrc), so bash, scripts and login
  # sessions miss it. The profile comes first so this flake's `pi` wrapper (bun,
  # not node) shadows bun's own node-shebang `pi` symlink.
  home.sessionPath = [
    "/etc/profiles/per-user/${config.home.username}/bin"
    "${config.home.homeDirectory}/.cache/.bun/bin"
  ];

  xdg.mimeApps.enable = true;
  xdg.mimeApps.associations.added = associations;
  xdg.mimeApps.defaultApplications = associations;

  fonts.fontconfig.enable = true;

  gtk = {
    enable = true;
    iconTheme.package = pkgs.papirus-icon-theme;
    iconTheme.name = "ePapirus";
    theme.package = pkgs.layan-gtk-theme;
    theme.name = "Layan-Dark-Solid";
    font.name = "Roboto";
    font.package = pkgs.noto-fonts;
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-button-images = false;
      gtk-menu-images = false;
      gtk-toolbar-style = "GTK_TOOLBAR_ICONS";
    };
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = pkgs.oreo-cursors-plus;
    name = "oreo_black_cursors";
    size = 30;
  };

  home.packages = with pkgs; [
    pi
    wl-clipboard
  ];

}
