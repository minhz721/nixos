{ pkgs, ... }:
let
  pname = "thorium";
  version = "158.0.8127.41";
  url = "https://github.com/gz83/thorium/releases/download/M158.0.8127.41/Thorium_Browser_158.0.8127.41_AVX2.AppImage";
  hash = "sha256-Nw0+VAVpwKPvZ6Popm8/GgYl93WCwu+yWqUYDGYThhU=";
  src = pkgs.fetchurl {
    inherit url hash;
  };

  appimageContents = pkgs.appimageTools.extract {
    inherit pname version src;
  };

  thoriumPkg = pkgs.appimageTools.wrapType2 {
    inherit pname version src;

    extraInstallCommands = ''
      # Desktop entry
      desktop_src=$(
        find "${appimageContents}" \
          -maxdepth 4 \
          -name "thorium-browser.desktop" \
          -print -quit
      )

      if [ -z "$desktop_src" ]; then
        echo "thorium-browser.desktop not found in the AppImage" >&2
        exit 1
      fi

      desktop_file="$out/share/applications/thorium-browser.desktop"
      install -Dm444 "$desktop_src" "$desktop_file"

      # Only rewrite the command name, so the [Desktop Action ...] entries keep their
      # arguments (e.g. --incognito), and drop --no-sandbox to keep the sandbox enabled.
      sed -i -E \
        -e 's|^(Exec=)[^ ]*|\1thorium|' \
        -e 's| --no-sandbox||g' \
        "$desktop_file"
      sed -i 's/^Icon=.*/Icon=thorium/' "$desktop_file"

      # PNG icons: keep hicolor sizes if present, otherwise install from AppImage root/tree
      found_icon=""
      while IFS= read -r icon; do
        size=$(basename "$(dirname "$(dirname "$icon")")")
        case "$size" in
          [0-9]*x[0-9]*|scalable)
            install -Dm444 "$icon" "$out/share/icons/hicolor/$size/apps/thorium.png"
            install -Dm444 "$icon" "$out/share/icons/hicolor/$size/apps/thorium-browser.png"
            found_icon=1
            ;;
        esac
      done < <(find "${appimageContents}" -path "*/icons/hicolor/*" -iname "*thorium*.png")

      if [ -z "$found_icon" ]; then
        png_src=$(find "${appimageContents}" -maxdepth 2 -name "thorium-browser.png" -print -quit)
        [ -z "$png_src" ] && png_src=$(find "${appimageContents}" -maxdepth 3 -iname "*thorium*.png" -print -quit)
        if [ -n "$png_src" ]; then
          for size in 32x32 48x48 64x64 128x128 256x256 512x512; do
            install -Dm444 "$png_src" "$out/share/icons/hicolor/$size/apps/thorium.png"
            install -Dm444 "$png_src" "$out/share/icons/hicolor/$size/apps/thorium-browser.png"
          done
          install -Dm444 "$png_src" "$out/share/pixmaps/thorium.png"
          install -Dm444 "$png_src" "$out/share/pixmaps/thorium-browser.png"
        fi
      fi

      # SVG icon
      svg_src=$(
        find "${appimageContents}" \
          -maxdepth 3 \
          \( -name "thorium.svg" -o -iname "*thorium*.svg" \) \
          -print -quit
      )

      if [ -n "$svg_src" ]; then
        install -Dm444 \
          "$svg_src" \
          "$out/share/icons/hicolor/scalable/apps/thorium.svg"
        install -Dm444 \
          "$svg_src" \
          "$out/share/icons/hicolor/scalable/apps/thorium-browser.svg"
      fi

      # Ensure hicolor index.theme exists and point Icon= directly to the installed icon
      install -Dm444 "${pkgs.hicolor-icon-theme}/share/icons/hicolor/index.theme" "$out/share/icons/hicolor/index.theme"
      if [ -e "$out/share/icons/hicolor/256x256/apps/thorium-browser.png" ]; then
        sed -i "s|^Icon=.*|Icon=$out/share/icons/hicolor/256x256/apps/thorium-browser.png|" "$desktop_file"
      elif [ -e "$out/share/icons/hicolor/scalable/apps/thorium-browser.svg" ]; then
        sed -i "s|^Icon=.*|Icon=$out/share/icons/hicolor/scalable/apps/thorium-browser.svg|" "$desktop_file"
      fi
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

  thoriumWrapped = pkgs.symlinkJoin {
    name = "${thoriumPkg.name}-wrapped";
    paths = [ thoriumPkg ];
    nativeBuildInputs = [
      pkgs.makeWrapper
    ];
    postBuild = ''
      rm -f "$out/bin/thorium"
      makeWrapper \
        "${thoriumPkg}/bin/thorium" \
        "$out/bin/thorium" \
        --add-flags "--ozone-platform=wayland" \
        --add-flags "--enable-wayland-ime"
    '';
    meta = thoriumPkg.meta;
  };
in
{
  home.packages = [
    thoriumWrapped
  ];
}
