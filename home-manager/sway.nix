{
  config,
  pkgs,
  lib,
  theme,
  ...
}:
let
  mod = "Mod4";
  c = theme.colors;
  inherit (theme) bare;
  # Start hyprlock only once, in the background so swayidle (-w) is not blocked until unlock.
  lock = "${pkgs.procps}/bin/pidof hyprlock || ${config.programs.hyprlock.package}/bin/hyprlock &";
  swaymsg = "${pkgs.swayfx}/bin/swaymsg";
in
{
  home.packages = with pkgs; [
    wbg
    grim
    slurp
    wl-clipboard
    libnotify
    autotiling-rs
  ];

  services.fnott = {
    enable = true;
    settings = {
      main = {
        default-timeout = 5;
        title-font = "Maple Mono NF:size=11:weight=bold";
        summary-font = "Maple Mono NF:size=10";
        body-font = "Maple Mono NF:size=10";
        background = "${bare c.base}ff";
        title-color = "${bare c.text}ff";
        summary-color = "${bare c.text}ff";
        body-color = "${bare c.text}ff";
        border-color = "${bare c.mauve}ff";
        border-size = 2;
        border-radius = 8;
        edge-margin-vertical = 10;
        edge-margin-horizontal = 10;
        padding-vertical = 10;
        padding-horizontal = 10;
      };
      critical = {
        border-color = "${bare c.red}ff";
        default-timeout = 0;
      };
    };
  };

  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = true;
      };
      background = [
        {
          path = "screenshot";
          blur_passes = 2;
          blur_size = 7;
          noise = 0.0117;
          contrast = 0.8916;
          brightness = 0.8172;
          vibrancy = 0.1696;
        }
      ];
      input-field = [
        {
          monitor = "DP-1";
          size = "250, 60";
          outline_thickness = 2;
          dots_size = 0.2;
          dots_spacing = 0.2;
          dots_center = true;
          outer_color = "rgba(${bare c.mauve}ff)";
          inner_color = "rgba(${bare c.base}ff)";
          font_color = "rgba(${bare c.text}ff)";
          fade_on_empty = false;
          placeholder_text = "<i>Enter Password...</i>";
          hide_input = false;
          position = "0, -120";
          halign = "center";
          valign = "center";
        }
      ];
      label = [
        {
          text = "$TIME";
          color = "rgba(${bare c.text}ff)";
          font_size = 120;
          font_family = "Maple Mono NF";
          position = "0, 80";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };

  # Lock after 10 minutes idle, turn the screens off after 15.
  services.swayidle = {
    enable = true;
    timeouts = [
      {
        timeout = 600;
        command = lock;
      }
      {
        timeout = 900;
        command = "${swaymsg} 'output * power off'";
        resumeCommand = "${swaymsg} 'output * power on'";
      }
    ];
    events = {
      before-sleep = "${lock} ${pkgs.coreutils}/bin/sleep 1";
      inherit lock;
    };
  };

  wayland.windowManager.sway = {
    enable = true;
    package = null;
    checkConfig = false;
    extraConfig = ''
      client.focused          ${c.yellow}   ${c.yellow}   ${c.base}   ${c.yellow}     ${c.yellow}
      client.focused_inactive ${c.surface0}   ${c.surface0}   ${c.text}   ${c.surface0}     ${c.surface0}
      client.unfocused        ${c.base}   ${c.base}   ${c.text}   ${c.base}     ${c.base}

      # SwayFX
      corner_radius 8
      animation_duration_ms 300
      default_dim_inactive 0.0
      blur disable
      shadows disable
    '';

    config = {
      modifier = mod;
      terminal = "footclient";
      menu = "fuzzel";
      workspaceOutputAssign = [
        {
          workspace = "1";
          output = "DP-1";
        }
        {
          workspace = "2";
          output = "HDMI-A-1";
        }
      ];
      output = {
        "DP-1" = {
          mode = "2560x1440@200Hz";
          pos = "0 0";
        };
        "HDMI-A-1" = {
          mode = "1920x1080@60Hz";
          pos = "320 1440";
        };
      };
      startup = [
        {
          command = "$HOME/.config/fuzzel/scripts/wallpaper.sh --restore";
          always = true;
        }
        { command = "fcitx5 -d"; }
        { command = "swaymsg focus output DP-1"; }
        {
          command = "sh -c 'pkill -x autotiling-rs || true; autotiling-rs'";
          always = true;
        }
      ];
      bars = [
        {
          command = "${pkgs.waybar}/bin/waybar";
        }
      ];
      window = {
        border = 2;
        titlebar = false;
        commands =
          map
            (criteria: {
              command = "floating enable, move position center";
              inherit criteria;
            })
            [
              { app_id = "^(mpv|imv|cava|\\.blueman-manager-wrapped|blueman-manager|org\\.fcitx\\..*)$"; }
              { title = "(?i)Mission Center"; }
              {
                app_id = "^[Tt]hunar$";
                title = "^(?!(.* - )?Thunar$).+";
              }
            ];
      };
      floating = {
        border = 5;
        titlebar = false;
      };
      gaps = {
        inner = 6;
        outer = 4;
      };
      keybindings = lib.mkOptionDefault {
        # Core
        "${mod}+q" = "kill";
        "${mod}+Shift+r" = "reload";
        "${mod}+l" = "exec hyprlock";

        # Screenshot
        "--no-repeat ${mod}+Shift+s" =
          "exec sh -c 'pkill -x slurp; mkdir -p ~/Pictures/Screenshots && geom=$(slurp) && grim -g \"$geom\" - | tee ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png | wl-copy'";
        "${mod}+p" =
          "exec sh -c 'mkdir -p ~/Pictures/Screenshots && out=$(swaymsg -t get_outputs | ${pkgs.jq}/bin/jq -r \".[] | select(.focused) | .name\") && grim -o \"$out\" - | tee ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png | wl-copy'";

        # Apps
        "${mod}+e" = "exec thunar";
        "${mod}+b" = "exec thorium";
        "${mod}+c" = "exec subl";

        # Layout
        "${mod}+f" = "fullscreen toggle";
        "${mod}+Shift+f" = "floating toggle";
        "${mod}+t" = "layout toggle split";
        "${mod}+Shift+b" = "splith";
        "${mod}+Shift+v" = "splitv";

        # Resize
        "${mod}+Ctrl+Left" = "resize shrink width 20 px";
        "${mod}+Ctrl+Down" = "resize grow height 20 px";
        "${mod}+Ctrl+Up" = "resize shrink height 20 px";
        "${mod}+Ctrl+Right" = "resize grow width 20 px";

        # Media keys
        "--locked XF86AudioRaiseVolume" = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05+ -l 1.0";
        "--locked XF86AudioLowerVolume" = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05-";
        "--locked XF86AudioMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        "--locked XF86AudioMicMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
      };
    };
  };
}
