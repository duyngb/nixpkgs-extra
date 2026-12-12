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
  version = "0.44.1";

  src = fetchFromGitHub {
    owner = "nklmilojevic";
    repo = "sofka";
    tag = "v${f.version}";
    hash = "sha256-MOFtnjO1vTrWmuX8sOh8LE3NaQUPntD5ctmlGMcHwpQ=";
  };
  cargoHash = "sha256-+Jho0WTYFnJs1JNT32dhs3J1xceAYBhbFnVVORMWpFw=";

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
    changelog = "https://github.com/nklmilojevic/sofka/blob/${f.src.tag}/CHANGELOG.md";
    license = [
      lib.licenses.mit
      lib.licenses.asl20
    ];
    mainProgram = "sofka";
  };
})
