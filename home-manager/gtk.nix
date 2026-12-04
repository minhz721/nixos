{ config, pkgs, ... }:

let
  themeName = "adw-gtk3-dark";
  iconThemeName = "Papirus-Dark";
  font = {
    name = "Maple Mono NF";
    size = 12;
  };
  cursor = {
    name = "Adwaita";
    size = 16;
    package = pkgs.adwaita-icon-theme;
  };

  dirs = config.xdg.userDirs;
in
{
  # Cursor
  home.pointerCursor = {
    enable = true;
    inherit (cursor) name package size;
    x11.enable = true;
  };

  # GTK
  gtk = {
    enable = true;
    theme = {
      name = themeName;
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = iconThemeName;
      package = pkgs.papirus-icon-theme;
    };
    inherit font;

    gtk3 = {
      extraConfig = {
        gtk-application-prefer-dark-theme = true;
        gtk-recent-files-max-age = 0;
        gtk-recent-files-limit = 0;
      };
      bookmarks = [
        "file://${dirs.download} Downloads"
        "file://${dirs.documents} Documents"
        "file://${dirs.videos} Videos"
        "file://${dirs.music} Music"
        "file://${dirs.pictures} Pictures"
      ];
    };

    gtk4 = {
      theme = null;
      extraConfig = {
        gtk-application-prefer-dark-theme = true;
        gtk-recent-files-max-age = 0;
      };
    };
  };

  dconf = {
    enable = true;
    settings."org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  # Qt
  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };

  # XSettings for Sway
  services.xsettingsd = {
    enable = true;
    settings = {
      "Net/ThemeName" = themeName;
      "Net/IconThemeName" = iconThemeName;
      "Gtk/FontName" = "${font.name} ${toString font.size}";
      "Gtk/CursorThemeName" = cursor.name;
      "Gtk/CursorThemeSize" = cursor.size;
      "Gtk/DecorationLayout" = "menu:";
      "Gtk/PrimaryButtonWarpsSlider" = 0;
      "Gtk/ToolbarStyle" = 3;
    };
  };
}
