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
  version = "0.42.2";

  src = fetchFromGitHub {
    owner = "nklmilojevic";
    repo = "sofka";
    tag = "v${f.version}";
    hash = "sha256-Uxb8VVKVmj1EzqNaCKaZeAQqLv27MRgwwkk951v+xqM=";
  };
  cargoHash = "sha256-bj7m0wYkNCrdiGKhcZZ+zj3Wlr14dt850uHIE+bGug4=";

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
