{
  pkgs,
  lib,
  config,
  theme,
  ...
}:
let
  mod = "Mod4";
  c = theme.colors;
  inherit (theme) bare;
in
{
  home.packages = with pkgs; [
    swaybg
    grim
    slurp
    wl-clipboard
    libnotify
    autotiling-rs
  ];

  services.mako = {
    enable = true;
    settings = {
      default-timeout = 5000;
      font = "Maple Mono NF";
      background-color = "${c.base}ff";
      text-color = "${c.text}ff";
      border-color = "${c.mauve}ff";
      border-size = 2;
      border-radius = 8;
      margin = "10,10";
      padding = "10";
    };
  };

  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        disable_loading_bar = true;
        grace = 0;
        hide_cursor = true;
      };
      background = [
        {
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

  wayland.windowManager.sway = {
    enable = true;
    package = null;
    checkConfig = false;

    extraConfig = ''
      # exec --no-startup-id swaymsg workspace 1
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
        { command = ''swaymsg "workspace 2; workspace 1"''; }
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

      # bars = [
      #   {
      #     command = "/run/current-system/sw/bin/swaybar";
      #     statusCommand = "${pkgs.i3status-rust}/bin/i3status-rs ${config.xdg.configHome}/i3status-rust/config-default.toml";
      #     position = "top";
      #     workspaceButtons = true;
      #     trayOutput = "none";
      #     fonts = {
      #       names = [ "Maple Mono NF" ];
      #       size = 13.0;
      #     };
      #     colors = {
      #       background = c.base;
      #       statusline = c.text;
      #       separator = c.surface1;
      #       focusedWorkspace = {
      #         border = c.mauve;
      #         background = c.mauve;
      #         text = c.base;
      #       };
      #       activeWorkspace = {
      #         border = c.surface1;
      #         background = c.surface0;
      #         text = c.text;
      #       };
      #       inactiveWorkspace = {
      #         border = c.surface0;
      #         background = c.base;
      #         text = c.subtext0;
      #       };
      #       urgentWorkspace = {
      #         border = c.red;
      #         background = c.red;
      #         text = c.base;
      #       };
      #     };
      #     extraConfig = ''
      #       status_padding 5
      #     '';
      #   }
      # ];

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
        # --no-repeat: holding the keys must not start a new slurp on every key repeat.
        # pkill: pressing the keys again replaces the selection overlay instead of stacking a second one.
        "--no-repeat ${mod}+Shift+s" =
          "exec sh -c 'pkill -x slurp; mkdir -p ~/Pictures/Screenshots && geom=$(slurp) && grim -g \"$geom\" - | tee ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png | wl-copy'";
        "${mod}+p" =
          "exec sh -c 'mkdir -p ~/Pictures/Screenshots && out=$(swaymsg -t get_outputs | ${pkgs.jq}/bin/jq -r \".[] | select(.focused) | .name\") && grim -o \"$out\" - | tee ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png | wl-copy'";

        # Apps
        "${mod}+e" = "exec pcmanfm";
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
