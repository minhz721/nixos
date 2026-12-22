{
  pkgs,
  lib,
  ...
}:
let
  extract = pkgs.writeShellApplication {
    name = "archive-extract";
    runtimeInputs = with pkgs; [
      libarchive
      unrar
      libnotify
      coreutils
    ];
    text = ''
      shopt -s dotglob nullglob

      extract_one() {
        local file="$1" dir base name tmp
        dir="$(dirname "$file")"
        base="$(basename "$file")"

        name="''${base%.*}"
        name="''${name%.tar}"

        tmp="$(mktemp -d -p "$dir" ".extract.XXXXXX")" || return 1

        case "''${base,,}" in
          *.rar)
            unrar x -idq -y "$file" "$tmp/" || { rm -rf "$tmp"; return 1; }
            ;;
          *)
            bsdtar -xf "$file" -C "$tmp" || { rm -rf "$tmp"; return 1; }
            ;;
        esac

        local entries=("$tmp"/*) src dest final n=1
        if [ "''${#entries[@]}" -eq 1 ]; then
          src="''${entries[0]}"
          dest="$dir/$(basename "$src")"
        else
          src="$tmp"
          dest="$dir/$name"
        fi

        final="$dest"
        while [ -e "$final" ]; do
          final="$dest ($n)"
          n=$((n + 1))
        done

        mv "$src" "$final" || { rm -rf "$tmp"; return 1; }
        rm -rf "$tmp"
        notify-send -t 3000 "Extracted" "$(basename "$final")"
      }

      for f in "$@"; do
        if ! extract_one "$f"; then
          notify-send -u critical "Extraction failed" "$(basename "$f")"
        fi
      done
    '';
  };

  archiveMimes = [
    "application/zip"
    "application/vnd.rar"
    "application/x-rar"
    "application/x-7z-compressed"
    "application/x-tar"
    "application/x-compressed-tar"
    "application/x-bzip-compressed-tar"
    "application/x-xz-compressed-tar"
    "application/x-zstd-compressed-tar"
  ];

  assoc = app: types: lib.genAttrs types (_: [ app ]);
in
{
  home.packages = [
    extract
  ];

  xdg.configFile."Thunar/uca.xml".text = ''
    <?xml version="1.0" encoding="UTF-8"?>
    <actions>
    <action>
      <icon>package-x-generic</icon>
      <name>Extract here</name>
      <unique-id>archive-extract-1</unique-id>
      <command>${extract}/bin/archive-extract %F</command>
      <description>Extract the selected archives next to them</description>
      <patterns>*.zip;*.rar;*.7z;*.tar;*.tar.gz;*.tgz;*.tar.bz2;*.tbz2;*.tar.xz;*.txz;*.tar.zst</patterns>
    </action>
    <action>
      <icon>utilities-terminal</icon>
      <name>Open Terminal Here</name>
      <unique-id>open-terminal-here-1</unique-id>
      <command>footclient --working-directory=%f</command>
      <description>Open a terminal in this folder</description>
      <patterns>*</patterns>
      <directories/>
    </action>
    </actions>
  '';

  xdg.configFile."xfce4/helpers.rc".text = ''
    TerminalEmulator=footclient
  '';

  xdg.configFile."xfce4/xfconf/xfce-perchannel-xml/thunar.xml" = {
    force = true;
    text = ''
      <?xml version="1.0" encoding="UTF-8"?>

      <channel name="thunar" version="1.0">
        <property name="last-view" type="string" value="ThunarDetailsView"/>
        <property name="last-show-hidden" type="bool" value="true"/>
      </channel>
    '';
  };

  xdg.desktopEntries.archive-extract = {
    name = "Extract Archive";
    exec = "${extract}/bin/archive-extract %F";
    mimeType = archiveMimes;
    terminal = false;
    noDisplay = true;
  };

  xdg.mimeApps.defaultApplications = {
    "inode/directory" = [ "thunar.desktop" ];
  }
  // assoc "archive-extract.desktop" archiveMimes;
}
