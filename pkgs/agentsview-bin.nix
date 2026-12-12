{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  installShellFiles,
}:

stdenv.mkDerivation (rec {
  pname = "agentsview-bin";
  version = "0.51.0";

  src = fetchurl {
    url = "https://github.com/kenn-io/agentsview/releases/download/v${version}/agentsview_${version}_linux_amd64.tar.gz";
    sha256 = "sha256-2jcK9UfPJE1zZf+1liX50ooMe4W6ZrP8WPrl98QJKDo=";
  };

  dontUnpack = true; # archive has no top-level dir
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontAutoPatchelf = true; # call manually

  nativeBuildInputs = [
    autoPatchelfHook
    installShellFiles
  ];

  buildInputs = [
    stdenv.cc.cc.lib
  ];

  strictDeps = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    tar -xf $src -C $out/bin
    runHook postInstall
  '';

  postInstall = ''
    autoPatchelf -- $out/bin/agentsview
    installShellCompletion --cmd agentsview \
      --bash <($out/bin/agentsview completion bash) \
      --fish <($out/bin/agentsview completion fish) \
      --zsh  <($out/bin/agentsview completion zsh)
  '';

  meta = {
    homepage = "https://agentsview.io";
    changelog = "https://github.com/kenn-io/agentsview/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "agentsview";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
