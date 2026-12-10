{
  lib,
  fetchFromGitHub,
  makeBinaryWrapper,
  versionCheckHook,
  rustPlatform,
  pkg-config,
  libblake3,
  oniguruma,
  protobuf,
  trufflehog,
  zstd,
}:

rustPlatform.buildRustPackage (f: {
  pname = "funes";
  version = "1.15.0";

  src = fetchFromGitHub {
    owner = "huggingface";
    repo = "funes";
    tag = "v${f.version}";
    hash = "sha256-I9J0lQiA2yRLDlmTUQvOWhtsUYHTS56ean9OojEzSO0=";
  };

  cargoHash = "sha256-0kCpk36MJVBgkJelrbgT6YU15J+wz77qiltGfqKP/rI=";

  buildInputs = [
    libblake3
    oniguruma
    zstd
  ];

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
    protobuf
  ];

  postPatch = ''
    sed -i -E 's/^version = ".+"$/version = "${f.version}"/' Cargo.toml
  '';

  # trufflehog in nixpkgs has '--no-update' set in the wrapped exe.
  # funes calls trufflehog with '--no-update' added unconditinally,
  # and trufflehog did not like that.
  postInstall = ''
    wrapProgram $out/bin/funes \
      --set-default FUNES_TRUFFLEHOG $trufflehog/bin/.trufflehog-wrapped
  '';

  env = {
    ONIGURUMA_DYNAMIC = true;
    inherit trufflehog;
  };

  doCheck = false;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  meta = {
    homepage = "https://github.com/huggingface/funes";
    changelog = "https://github.com/huggingface/funes/releases/tag/v${f.version}";
    license = lib.licenses.asl20;
    mainProgram = "funes";
  };
})
