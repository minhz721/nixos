{
  config,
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
        chmod 755 "$tmp"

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
    pkgs.pcmanfm
    pkgs.ffmpegthumbnailer # video thumbnails
  ];

  # PCManFM (libfm) context-menu actions.
  xdg.dataFile."file-manager/actions/extract-here.desktop".text = ''
    [Desktop Entry]
    Type=Action
    Name=Extract here
    Icon=package-x-generic
    Profiles=default;

    [X-Action-Profile default]
    MimeTypes=${lib.concatStringsSep ";" archiveMimes};
    Exec=${extract}/bin/archive-extract %F
  '';

  xdg.dataFile."file-manager/actions/open-terminal.desktop".text = ''
    [Desktop Entry]
    Type=Action
    Name=Open Terminal Here
    Icon=utilities-terminal
    TargetLocation=true
    Profiles=default;

    [X-Action-Profile default]
    MimeTypes=inode/directory;
    Exec=footclient --working-directory=%f
  '';

  # Set only these keys: libfm.conf stays a normal file, so PCManFM can still save the rest.
  # Close PCManFM before switching, or it may write its old values back.
  home.activation.libfmSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    conf="${config.xdg.configHome}/libfm/libfm.conf"
    run mkdir -p "$(dirname "$conf")"
    run ${pkgs.crudini}/bin/crudini --set "$conf" config terminal footclient
    run ${pkgs.crudini}/bin/crudini --set "$conf" ui small_icon_size 24
    run ${pkgs.crudini}/bin/crudini --set "$conf" ui pane_icon_size 24
  '';

  xdg.desktopEntries.archive-extract = {
    name = "Extract Archive";
    exec = "${extract}/bin/archive-extract %F";
    mimeType = archiveMimes;
    terminal = false;
    noDisplay = true;
  };

  xdg.mimeApps.defaultApplications = {
    "inode/directory" = [ "pcmanfm.desktop" ];
  }
  // assoc "archive-extract.desktop" archiveMimes;
}
