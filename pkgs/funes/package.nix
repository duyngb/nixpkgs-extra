{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  libblake3,
  oniguruma,
  protobuf,
  zstd,
}:

rustPlatform.buildRustPackage (f: {
  pname = "funes";
  version = "1.14.0";

  src = fetchFromGitHub {
    owner = "huggingface";
    repo = "funes";
    tag = "v${f.version}";
    hash = "sha256-gsiJqHcu9qqyKXn6cVU/UfxxrW3nWE9C3nqk1UI+KNE=";
  };

  cargoHash = "sha256-zAk+sz7Qlnrnln0RrDWq6KO8pQ7VKNU4BTXP0iK38qo=";

  buildInputs = [
    libblake3
    oniguruma
    zstd
  ];

  nativeBuildInputs = [
    pkg-config
    protobuf
  ];

  env = {
    ONIGURUMA_DYNAMIC = true;
  };

  doCheck = false;

  meta = {
    homepage = "https://github.com/huggingface/funes";
    changelog = "https://github.com/huggingface/funes/releases/tag/v${f.version}";
    license = lib.licenses.asl20;
    mainProgram = "funes";
  };
})
