{ pkgs, ... }:
let
  pname = "misterdownloadmanager";
  version = "0.6.1";
  url = "https://github.com/anefzaoui/misterdownloadmanager/releases/download/v0.6.1/MisterDownloadManager-0.6.1-linux-x86_64.AppImage";
  hash = "sha256-3hqmGThb2VQjhA8GTkv0fyt2TwbdhE/pUloIfDWRy9s=";

  hostName = "com.misterdownloadmanager.host";
  extensionId = "ejoleppdfgjdndddcjoehopknmlglojp";

  src = pkgs.fetchurl {
    inherit url hash;
  };

  appimageContents = pkgs.appimageTools.extractType2 {
    inherit pname version src;
  };

  mdmWrapped = pkgs.appimageTools.wrapType2 {
    inherit pname version src;

    extraPkgs =
      pkgs: with pkgs; [
        libayatana-appindicator
        webkitgtk_4_1
        libsoup_3
      ];

    extraInstallCommands = ''
      # Đóng gói thêm binary native messaging host cho extension trình duyệt
      nmhost_bin=$(find "${appimageContents}" -name "misterdownloadmanager-nmhost" -type f -print -quit)
      if [ -n "$nmhost_bin" ]; then
        install -Dm755 "$nmhost_bin" "$out/bin/misterdownloadmanager-nmhost"
      fi

      install -Dm644 "${appimageContents}/usr/share/applications/"*.desktop \
        "$out/share/applications/${pname}.desktop" 2>/dev/null || true

      if [ -f "$out/share/applications/${pname}.desktop" ]; then
        substituteInPlace "$out/share/applications/${pname}.desktop" \
          --replace-warn 'Exec=AppRun' "Exec=${pname}" \
          --replace-warn 'Exec=MisterDownloadManager' "Exec=${pname}"
      fi

      if [ -d "${appimageContents}/usr/share/icons" ]; then
        cp -r "${appimageContents}/usr/share/icons" "$out/share/"
      fi
    '';

    meta = with pkgs.lib; {
      description = "Mister Download Manager";
      homepage = "https://github.com/anefzaoui/misterdownloadmanager";
      license = licenses.gpl3Only;
      platforms = [ "x86_64-linux" ];
      mainProgram = pname;
    };
  };

  nativeHostManifest = builtins.toJSON {
    name = hostName;
    description = "Mister Download Manager Native Messaging Host";
    path = "${mdmWrapped}/bin/misterdownloadmanager-nmhost";
    type = "stdio";
    allowed_origins = [
      "chrome-extension://${extensionId}/"
    ];
  };
in
{
  home.packages = [
    mdmWrapped
  ];

  home.file = {
    ".config/thorium/NativeMessagingHosts/${hostName}.json".text = nativeHostManifest;
  };
}
