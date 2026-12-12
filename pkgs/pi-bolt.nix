{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation rec {
  pname = "pi-bolt";
  version = "1.4.0";

  # Linux x86-64 glibc, JIT build: runtime-loaded extensions (our whole
  # extension set) are JIT-compiled instead of interpreted.
  src = fetchurl {
    url = "https://github.com/opensec-git/Pi-Bolt/releases/download/bolt-v${version}/pi-bolt-linux-x64-jit.tar.xz";
    hash = "sha256-TqBOqUF7iVTNHbF1uaC36I2PmmYAndux1vQOWu4eiJU=";
  };

  sourceRoot = "pi-bolt-linux-x64-jit";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib $out/bin
    cp -r . $out/lib/pi-bolt
    ln -s $out/lib/pi-bolt/pi $out/bin/pi-bolt
    runHook postInstall
  '';

  meta = {
    description = "The pi coding agent compiled to native code";
    homepage = "https://pi-bolt.opensec.in/";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
  };
}
