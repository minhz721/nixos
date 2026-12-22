{
  pkgs,
  user,
  ...
}:

{
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # programs.sway enables services.graphical-desktop, which turns speech-dispatcher on by default
  # (espeak-ng, flite, pico). Nothing here uses a screen reader.
  services.speechd.enable = false;

  # Fonts
  fonts = {
    packages = with pkgs; [
      maple-mono.NF

      # Fallback fonts: Maple Mono stays the first choice, these only fill in the glyphs it lacks.
      noto-fonts # Latin / Vietnamese / symbols, plus a proportional serif for web pages
      noto-fonts-color-emoji # emoji in Thorium, Telegram, GTK apps
    ];

    fontconfig = {
      enable = true;
      defaultFonts = {
        monospace = [ "Maple Mono NF" ];
        sansSerif = [ "Maple Mono NF" ];
      };
    };
  };

  # Vietnamese Input Method (Fcitx5 + Bamboo)
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      ignoreUserConfig = true;
      addons = with pkgs; [
        fcitx5-bamboo
        fcitx5-gtk
      ];
      settings = {
        inputMethod = {
          GroupOrder."0" = "Default";
          "Groups/0" = {
            Name = "Default";
            "Default Layout" = "us";
            DefaultIM = "keyboard-us";
          };
          "Groups/0/Items/0".Name = "keyboard-us";
          "Groups/0/Items/1".Name = "bamboo";
        };
        globalOptions = {
          "Hotkey/TriggerKeys"."0" = "Control+Shift_L";
          "Hotkey/AltTriggerKeys"."0" = "";
        };
      };
    };
  };

  # SwayFX & Wayland Session Variables
  programs.sway = {
    enable = true;
    package = pkgs.swayfx;
    wrapperFeatures.gtk = true;
    extraPackages = [ ];
  };

  # hyprlock comes from Home Manager, so the system needs a PAM service for it.
  # Without this it falls back to the `su` service to check the password.
  security.pam.services.hyprlock = { };

  environment.sessionVariables = {
    MESA_SHADER_CACHE_MAX_SIZE = "2G";
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    QT_QPA_PLATFORM = "wayland;xcb";
    _JAVA_AWT_WM_NONREPARENTING = "1";
    XMODIFIERS = "@im=fcitx";
    SDL_IM_MODULE = "fcitx";
  };

  # Noctalia Greeter
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      appearance.scheme = "Catppuccin";
      keyboard.layout = "us";
      output.name = "DP-1";
      user.default = user;
    };
  };

  # Thunar file manager (GTK3)
  programs.thunar = {
    enable = true;
    plugins = with pkgs.xfce; [
      thunar-volman
    ];
  };
  programs.xfconf.enable = true;
  services.tumbler.enable = true;
  services.gvfs.enable = true;
}
