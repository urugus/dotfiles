{ lib, stdenv, stdenvNoCC, fetchurl, unzip, autoPatchelfHook, gh }:

let
  version = "2.108.0";
  release = {
    aarch64-darwin = {
      asset = "macOS_arm64.zip";
      sha256 = "1d64e18a3b08c9c22109179b4c7e71efee59851afdcf36a67f0dbedbb77dc509";
    };
    aarch64-linux = {
      asset = "linux_arm64.tar.gz";
      sha256 = "46bb1b078dc84ce817b6a14dc1eeb3e1d7c7e6c16f61a84b73ed8a2f4466df02";
    };
    x86_64-linux = {
      asset = "linux_amd64.tar.gz";
      sha256 = "09e70fd99387e52be0194131aafbac111d3404970ccc0a936f77654bba5f691e";
    };
  }.${stdenv.hostPlatform.system};
in
# Use the security release until the locked nixpkgs includes it.
# https://github.com/cli/cli/releases/tag/v2.108.0
if lib.versionAtLeast gh.version version then gh else stdenvNoCC.mkDerivation {
  pname = "gh";
  inherit version;
  src = fetchurl {
    url = "https://github.com/cli/cli/releases/download/v${version}/gh_${version}_${release.asset}";
    inherit (release) sha256;
  };
  nativeBuildInputs = [ unzip ] ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];
  installPhase = ''
    runHook preInstall
    install -Dm755 bin/gh "$out/bin/gh"
    runHook postInstall
  '';
  meta = {
    description = "GitHub CLI";
    homepage = "https://cli.github.com/";
    license = lib.licenses.mit;
    mainProgram = "gh";
    platforms = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
  };
}
