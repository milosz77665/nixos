{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  installShellFiles,
  unzip,
  ripgrep,
  wayland,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:
let
  version = "2.4.1";
  sources = {
    x86_64-linux = {
      archive = "opencode-linux-x64.tar.gz";
      hash = "sha256-nd0Y4/r2Tq7M9qD8vJalx6FFIK5f1bYeW+UdiU9Hi0c=";
    };
    aarch64-linux = {
      archive = "opencode-linux-arm64.tar.gz";
      hash = "sha256-yyjPlFQa62KksupZl6mbXda65ZWncvNvvieSmfIDKk8=";
    };
    x86_64-darwin = {
      archive = "opencode-darwin-x64.zip";
      hash = "sha256-p6THWKMkiBOFMastgr6G4qFDjDXAF2ZPg9qh1bY7uCw=";
    };
    aarch64-darwin = {
      archive = "opencode-darwin-arm64.zip";
      hash = "sha256-laEB7alRCEePHbQ8/4/L1IEfbA55rx4WcwGEPGpI1zE=";
    };
  };
  source = sources.${stdenv.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  pname = "opencode-bin";
  inherit version;

  src = fetchurl {
    url = "https://github.com/anomalyco/opencode/releases/download/v${version}/${source.archive}";
    inherit (source) hash;
  };

  sourceRoot = ".";
  dontBuild = true;
  # Bun executables carry embedded application data which stripping can damage.
  dontStrip = true;

  nativeBuildInputs = [
    makeWrapper
    installShellFiles
    writableTmpDirAsHomeHook
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux autoPatchelfHook
  ++ lib.optional stdenv.hostPlatform.isDarwin unzip;

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall
    install -Dm755 opencode "$out/bin/opencode"
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/opencode" \
      --set OPENCODE_DISABLE_AUTOUPDATE true \
      --suffix PATH : ${lib.makeBinPath [ ripgrep ]} \
      ${lib.optionalString stdenv.hostPlatform.isLinux ''
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ wayland ]}
      ''}
  '';

  # Linux executables can only run after autoPatchelf's post-fixup hook.
  postInstallCheck = ''
    export HOME="$(mktemp -d)"
    export XDG_CONFIG_HOME="$HOME/config"
    export XDG_DATA_HOME="$HOME/data"
    export XDG_CACHE_HOME="$HOME/cache"
    export XDG_STATE_HOME="$HOME/state"
    export XDG_RUNTIME_DIR="$HOME/run"
    export TMPDIR="$HOME/tmp"
    mkdir -p "$XDG_RUNTIME_DIR" "$TMPDIR"
    installShellCompletion --cmd opencode \
      --bash <("$out/bin/opencode" --completions bash) \
      --zsh <("$out/bin/opencode" --completions zsh) \
      --fish <("$out/bin/opencode" --completions fish)
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  versionCheckProgramArg = "--version";
  versionCheckKeepEnvironment = [ "HOME" ];

  meta = {
    description = "OpenCode terminal AI coding agent (official prebuilt binary)";
    homepage = "https://opencode.ai";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames sources;
    mainProgram = "opencode";
  };
}
