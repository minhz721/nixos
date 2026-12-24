{ pkgs, ... }:
let
  pname = "thorium";
  version = "159.0.8154.74";
  url = "https://github.com/gz83/thorium/releases/download/M159.0.8154.74/Thorium_Browser_159.0.8154.74_AVX2.AppImage";
  hash = "sha256-yDivm1UnrLLbK0gqgUWEEXybErGXssvPagrDszyyIYI=";

  src = pkgs.fetchurl { inherit url hash; };

  contents = pkgs.appimageTools.extract { inherit pname version src; };

  thorium = pkgs.appimageTools.wrapType2 {
    inherit pname version src;

    extraInstallCommands = ''
      source ${pkgs.makeWrapper}/nix-support/setup-hook
      wrapProgram $out/bin/${pname} \
        --add-flags "--ozone-platform=wayland --enable-wayland-ime"

      mkdir -p $out/share
      cp -r ${contents}/usr/share/icons $out/share/

      desktop=$out/share/applications/thorium-browser.desktop
      install -Dm644 ${contents}/thorium-browser.desktop $desktop
      sed -i \
        -e 's| --no-sandbox||g' \
        -e "s|^Icon=.*|Icon=$out/share/icons/hicolor/256x256/apps/thorium-browser.png|" \
        $desktop
    '';

    meta = with pkgs.lib; {
      description = "Thorium Browser (AVX2)";
      homepage = "https://github.com/gz83/thorium";
      license = licenses.bsd3;
      sourceProvenance = [ sourceTypes.binaryNativeCode ];
      platforms = [ "x86_64-linux" ];
      mainProgram = pname;
    };
  };
in
{
  home.packages = [ thorium ];
}
