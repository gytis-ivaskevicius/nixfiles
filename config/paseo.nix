{ pkgs, lib, ... }:

let
  # `pi` is this flake's wrapper over the bun global install (see overlays),
  # which runs the bundle under bun instead of the node in its shebang.
  piCommand = "${pkgs.pi}/bin/pi";

  # `sg`/`agent-browser` live in bun's global bin dir, which is neither a Nix
  # profile nor otherwise on the daemon's PATH. Same list paseo's module
  # computes, plus bun's bin dir last so the profile's `pi` wrapper wins. The
  # module sets PATH with mkForce, so this uses mkOverride 40 to take precedence
  # over it; without it, terminals and sub-agents spawned by the daemon (bare
  # `pi`) can't find pi.
  bunBin = "/home/gytis/.cache/.bun/bin";
  paseoPath = lib.concatStringsSep ":" [
    "/home/gytis/.nix-profile/bin"
    "/home/gytis/.local/state/nix/profile/bin"
    "/etc/profiles/per-user/gytis/bin"
    bunBin
    # Ahead of sw/bin: sw/bin carries sudo's non-setuid stub, which shadows the
    # real wrapper for anything paseo spawns (agents, terminals).
    "/run/wrappers/bin"
    "/run/current-system/sw/bin"
    "/nix/var/nix/profiles/default/bin"
  ];
in
{
  services.paseo = {
    enable = true;
    package = pkgs.paseo;
    user = "gytis";
    group = "users";
    settings.features.webUi.enabled = true;

    # The bun-run pi wrapper, which also owns its own updates (`pi update --self`).
    environment.PI_COMMAND = piCommand;

    # pi and its voice recorder run under this daemon, not a shell, so they get
    # none of the user's shell env. @handy-computer/recorder links libasound.so.2
    # by bare soname, and NixOS has no /etc/ld.so.cache for it.
    environment.LD_LIBRARY_PATH = "${pkgs.libpulseaudio}/lib:${pkgs.alsa-lib}/lib";
  };

  systemd.services.paseo.environment.PATH = lib.mkOverride 40 paseoPath;
}
