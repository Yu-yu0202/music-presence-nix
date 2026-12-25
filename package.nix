{
  lib,
  fetchurl,
  appimageTools,
}:
let
  pname = "music-presence";
  version = "2.3.6";

  src = fetchurl {
    url = "https://github.com/ungive/discord-music-presence/releases/download/v${version}/musicpresence-${version}-linux-x86_64.AppImage";
    hash = "sha256-FCZ604QjKLNUhThPJUQ3tnPt1pHb6ipmPF/1Nlz2oLA=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm644 "${appimageContents}/musicpresence.desktop" \
      "$out/share/applications/musicpresence.desktop"
    substituteInPlace "$out/share/applications/musicpresence.desktop" \
      --replace-fail 'Exec=musicpresence' 'Exec=music-presence'

    mkdir -p "$out/share/icons"
    cp -r "${appimageContents}/usr/share/icons/hicolor" "$out/share/icons/"

    install -Dm644 "${appimageContents}/usr/share/doc/musicpresence/LICENSE.txt" \
      "$out/share/licenses/music-presence/LICENSE.txt"

    ln -s music-presence "$out/bin/musicpresence"
  '';

  # Use the Qt plugins shipped with the AppImage, not the host's Qt plugins.
  profile = ''
    unset QT_PLUGIN_PATH QT_QPA_PLATFORM_PLUGIN_PATH
  '';

  meta = {
    description = "Discord music status for any media player";
    homepage = "https://musicpresence.app/";
    changelog = "https://github.com/ungive/discord-music-presence/releases/tag/v${version}";
    license = lib.licenses.unfreeRedistributable;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "music-presence";
  };
}
