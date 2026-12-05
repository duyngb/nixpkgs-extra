{
  lib,
  fetchFromGitHub,
  clangStdenv,
  rustPlatform,
  installShellFiles,
  pkg-config,
  cmake,
  nix-update-script,
  aws-lc,
  zstd,
  useMoldLinker,
  withMold ? with clangStdenv.hostPlatform; isUnix && !isDarwin,
}:

let
  stdenv = if withMold then useMoldLinker clangStdenv else clangStdenv;
in
rustPlatform.buildRustPackage.override { inherit stdenv; } (f: {
  pname = "sofka";
  version = "0.41.0";

  src = fetchFromGitHub {
    owner = "nklmilojevic";
    repo = "sofka";
    tag = "v${f.version}";
    hash = "sha256-8Ah9kFS+skdcZBrT7AM9vx5+KAXgWzwUG9j1gWervfM=";
  };
  cargoHash = "sha256-PH3IxlScOpSn/0lkY2RhGUONKV8YqzQO0avv0C1nVqk=";

  buildInputs = [
    aws-lc
    cmake
    installShellFiles
    zstd
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  postInstall = ''
    installShellCompletion --cmd sofka \
      --bash <($out/bin/sofka completion bash) \
      --fish <($out/bin/sofka completion fish) \
      --zsh  <($out/bin/sofka completion zsh )
  '';

  doCheck = false; # can't test without network

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://sofka.rs";
    license = [
      lib.licenses.mit
      lib.licenses.asl20
    ];
    mainProgram = "sofka";
  };
})
