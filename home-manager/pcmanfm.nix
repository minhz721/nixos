{
  pkgs,
  lib,
  ...
}:
let
  extract = pkgs.writeShellApplication {
    name = "pcmanfm-extract";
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

  terminalHere = pkgs.writeShellScript "pcmanfm-terminal" ''
    if [ -n "''${1:-}" ]; then
      exec ${pkgs.alacritty}/bin/alacritty -e "$@"
    fi
    exec ${pkgs.alacritty}/bin/alacritty
  '';

  # terminalHere = pkgs.writeShellScript "pcmanfm-terminal" ''
  #   if [ -n "''${1:-}" ]; then
  #     exec ${pkgs.ghostty}/bin/ghostty +new-window -e "$@"
  #   fi
  #   exec ${pkgs.ghostty}/bin/ghostty +new-window
  # '';
in
{
  home.packages = [
    pkgs.pcmanfm
    extract
  ];

  xdg.dataFile."file-manager/actions/alacritty.desktop" = {
    force = true;
    text = ''
      [Desktop Entry]
      Type=Action
      Name=Open in Alacritty
      Tooltip=Open Alacritty
      Icon=Alacritty
      Profiles=profile-zero;

      [X-Action-Profile profile-zero]
      Name=Default profile
      MimeTypes=inode/directory;
      Exec=alacritty --working-directory %f
    '';
  };

  # xdg.dataFile."file-manager/actions/ghostty.desktop" = {
  #   force = true;
  #   text = ''
  #     [Desktop Entry]
  #     Type=Action
  #     Name=Open in Ghostty
  #     Tooltip=Open Ghostty
  #     Icon=com.mitchellh.ghostty
  #     Profiles=profile-zero;
  #
  #     [X-Action-Profile profile-zero]
  #     Name=Default profile
  #     MimeTypes=inode/directory;
  #     Exec=ghostty +new-window --working-directory=%f
  #   '';
  # };

  xdg.configFile."pcmanfm/default/pcmanfm.conf" = {
    force = true;
    text = ''
      [config]
      bm_open_method=0

      [volume]
      mount_on_startup=1
      mount_removable=1
      autorun=0

      [ui]
      always_show_tabs=0
      max_tab_chars=32
      win_width=900
      win_height=600
      splitter_pos=180
      media_in_new_tab=0
      desktop_folder_new_win=0
      change_tab_on_drop=1
      close_on_unmount=1
      focus_previous=0
      side_pane_mode=places
      view_mode=list
      show_hidden=1
      sort=name;ascending;
      toolbar=newtab;navigation;home;
      show_statusbar=1
      pathbar_mode_buttons=0
    '';
  };

  xdg.configFile."libfm/libfm.conf" = {
    force = true;
    text = ''
      [config]
      single_click=0
      use_trash=1
      confirm_del=1
      confirm_trash=0
      terminal=${terminalHere} %s
      archiver=
      thumbnail_local=1
      thumbnail_max=2048
      dir_specific=0

      [ui]
      big_icon_size=48
      small_icon_size=24
      pane_icon_size=24
      thumbnail_size=128
      show_thumbnail=1
      shadow_hidden=0
    '';
  };

  xdg.desktopEntries.pcmanfm-extract = {
    name = "Extract Archive";
    exec = "${extract}/bin/pcmanfm-extract %F";
    mimeType = archiveMimes;
    terminal = false;
    noDisplay = true;
  };

  xdg.mimeApps.defaultApplications = {
    "inode/directory" = [ "pcmanfm.desktop" ];
  }
  // assoc "pcmanfm-extract.desktop" archiveMimes;
}
