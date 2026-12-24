{ pkgs, ... }:
let
  pname = "misterdownloadmanager";
  version = "0.6.1";
  url = "https://github.com/anefzaoui/misterdownloadmanager/releases/download/v0.6.1/MisterDownloadManager-0.6.1-linux-x86_64.AppImage";
  hash = "sha256-3hqmGThb2VQjhA8GTkv0fyt2TwbdhE/pUloIfDWRy9s=";
  hostName = "com.misterdownloadmanager.host";
  extensionId = "ejoleppdfgjdndddcjoehopknmlglojp";
  src = pkgs.fetchurl { inherit url hash; };
  contents = pkgs.appimageTools.extract { inherit pname version src; };
  mdm = pkgs.appimageTools.wrapType2 {
    inherit pname version src;
    extraInstallCommands = ''
      install -Dm755 ${contents}/usr/bin/${pname}-nmhost $out/bin/${pname}-nmhost
      install -Dm444 ${contents}/usr/share/applications/${pname}.desktop \
        $out/share/applications/${pname}.desktop
      mkdir -p $out/share
      cp -r ${contents}/usr/share/icons $out/share/
    '';

    meta = with pkgs.lib; {
      description = "Mister Download Manager";
      homepage = "https://github.com/anefzaoui/misterdownloadmanager";
      license = licenses.gpl3Only;
      sourceProvenance = [ sourceTypes.binaryNativeCode ];
      platforms = [ "x86_64-linux" ];
      mainProgram = pname;
    };
  };
in
{
  home.packages = [ mdm ];
  xdg.configFile."thorium/NativeMessagingHosts/${hostName}.json".text = builtins.toJSON {
    name = hostName;
    description = "Mister Download Manager Native Messaging Host";
    path = "${mdm}/bin/${pname}-nmhost";
    type = "stdio";
    allowed_origins = [ "chrome-extension://${extensionId}/" ];
  };
}
