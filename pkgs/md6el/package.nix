{
  lib,
  stdenv,
  fetchgit,
  cmake,
  ninja,
  pkg-config,
  libsixel,
  curl,
}:

stdenv.mkDerivation (f: {
  pname = "md6el";
  version = "0.0.0-dev262411";

  src = fetchgit {
    name = "source";
    url = "https://tangled.org/janantos.tngl.sh/md6el";
    rev = "71b0129fd32c59e88d21d9a0422e6cb1122d1e3d";
    hash = "sha256-ws4Ob7MogNO2yHbjdO4R7M4zTiiEZD51QwHt8bWx5NU=";
  };

  patches = [
    ./0001-fix-include-paths.patch
  ];

  buildInputs = [
    curl
    libsixel
  ];

  nativeBuildInputs = [
    cmake
    ninja
    libsixel
    pkg-config
  ];

  meta = {
    description = "An interactive terminal markdown viewer";
    license = lib.licenses.mit;
    mainProgram = "md6el";
  };
})
