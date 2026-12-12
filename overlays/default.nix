final: prev: {
  shell-config = prev.callPackage ./shell-config { };

  # pi is installed by bun and updates itself (`pi update --self`), but its
  # bundle ships a `#!/usr/bin/env node` shebang and bun's global install keeps
  # it, so the ~/.cache/.bun/bin/pi symlink needs nodejs on PATH. This wrapper
  # runs the same bundle under bun instead; it must come earlier in PATH than
  # bun's global bin dir (see home.sessionPath). Nothing here vendors pi, so
  # self-updates are untouched.
  pi = prev.writeShellScriptBin "pi" ''
    exec ${final.bun}/bin/bun /home/gytis/.cache/.bun/install/global/node_modules/@earendil-works/pi-coding-agent/dist/bundle/cli.js "$@"
  '';
}
