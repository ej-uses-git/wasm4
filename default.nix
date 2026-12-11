{
  native,
  stdenv,
  fetchPnpmDeps,
  nodejs,
  pnpm_12,
  pnpmConfigHook,
  makeWrapper,
  lib,
}:
let
  pnpm = pnpm_12;
in
stdenv.mkDerivation (finalAttrs: {
  name = "wasm4";
  src = ./.;
  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpm
    makeWrapper
  ];
  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) src;
    inherit pnpm;
    pname = finalAttrs.name;
    fetcherVersion = 5;
    hash = "sha256-j8jcDvpPhEMfZD+K8q0hf33M6vvf0kkACuUyFXDLA7k=";
  };
  buildPhase = ''
    runHook preBuild
    pnpm -r build
    mkdir -p cli/assets/natives
    cp ${native}/bin/wasm4 cli/assets/natives/wasm4-${
      if stdenv.hostPlatform.isDarwin then "mac" else "linux"
    }
    rm cli/assets/runtime
    cp -r runtimes/web/dist cli/assets/runtime
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/wasm4
    pnpm --filter=wasm4 deploy $out/lib/wasm4 --prod
    makeWrapper $out/lib/wasm4/cli.js $out/bin/w4 --prefix PATH : ${lib.makeBinPath [ nodejs ]}
    runHook postInstall
  '';
})
