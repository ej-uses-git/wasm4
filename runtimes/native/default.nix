{
  lib,
  cmake,
  apple-sdk,
  stdenv,
}:
stdenv.mkDerivation {
  name = "wasm4";
  src = ./.;
  # cubeb's install rule uses CMAKE_SOURCE_DIR instead of PROJECT_SOURCE_DIR
  postPatch = ''
    substituteInPlace vendor/cubeb/CMakeLists.txt \
    --replace-fail '$'{CMAKE_SOURCE_DIR}/include '$'{PROJECT_SOURCE_DIR}/include
  '';
  nativeBuildInputs = [ cmake ] ++ lib.optional stdenv.hostPlatform.isDarwin apple-sdk;
}
