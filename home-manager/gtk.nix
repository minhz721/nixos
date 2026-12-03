{
  config,
  pkgs,
  ...
}:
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
  home.pointerCursor = {
    enable = true;
    inherit (cursor) name package size;
    x11.enable = true;
  };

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
        gtk-recent-files-max-age = 0;
        gtk-recent-files-limit = 0;
        gtk-application-prefer-dark-theme = true;
      };
      bookmarks = [
        "file://${dirs.download} Downloads"
        "file://${dirs.documents} Documents"
        "file://${dirs.videos} Videos"
        "file://${dirs.music} Music"
        "file://${dirs.pictures} Pictures"
      ];
    };

    gtk4.extraConfig = {
      gtk-recent-files-max-age = 0;
      gtk-application-prefer-dark-theme = true;
    };
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = themeName;
    icon-theme = iconThemeName;
    cursor-theme = cursor.name;
    cursor-size = cursor.size;
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };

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
