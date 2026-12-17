{ theme, ... }:
let
  c = theme.colors;
in
{
  programs.waybar = {
    enable = true;
    systemd.enable = false;
    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 36;
      margin-top = 6;
      margin-left = 10;
      margin-right = 10;
      spacing = 8;
      modules-left = [
        "sway/workspaces"
        "sway/window"
      ];
      modules-center = [
        "clock"
      ];
      modules-right = [
        "tray"
        "cpu"
        "temperature"
        "memory"
        "pulseaudio"
        "custom/control-center"
      ];
      "sway/workspaces" = {
        disable-scroll = true;
        all-outputs = false;
        sort-by-number = true;
        format = "{name}";
      };
      "sway/window" = {
        format = "{}";
        max-length = 40;
        icon = true;
        icon-size = 16;
      };
      clock = {
        format = " {:%H:%M   %d/%m/%Y}";
        format-alt = " {:%H:%M:%S   %A, %d %B %Y}";
        tooltip = false;
      };
      cpu = {
        format = "CPU: {usage}%";
        interval = 5;
      };
      memory = {
        format = "RAM: {used:0.1f}GB";
        interval = 5;
      };
      pulseaudio = {
        format = "{icon} {volume}%";
        format-muted = "󰝟 Mute";
        format-icons = {
          default = [
            ""
            ""
            ""
          ];
        };
        on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      };
      tray = {
        icon-size = 18;
        spacing = 10;
      };
      "custom/control-center" = {
        format = "";
        tooltip = false;
        on-click = "$HOME/.config/fuzzel/scripts/control-center.sh";
      };

      temperature = {
        # k10temp (AMD CPU). Stable PCI path: hwmonN numbers change between boots.
        hwmon-path-abs = "/sys/devices/pci0000:00/0000:00:18.3/hwmon";
        input-filename = "temp1_input";
        critical-threshold = 80;
        format-critical = "󰈸 {temperatureC}°C";
        format = " {temperatureC}°C";
        interval = 5;
      };
    };

    style = ''
      * {
        border: none;
        border-radius: 0;
        font-family: "Maple Mono NF", "Inter", sans-serif;
        font-weight: bold;
        font-size: 15px;
        min-height: 0;
      }

      window#waybar {
        background-color: transparent;
        color: ${c.text};
      }

      #workspaces,
      #window,
      #clock,
      #pulseaudio,
      #cpu,
      #memory,
      #temperature,
      #tray,
      #custom-control-center {
        background-color: ${c.base};
        padding: 4px 12px;
        border-radius: 12px;
        border: 1px solid ${c.surface0};
      }

      #workspaces button {
        padding: 0 5px;
        color: ${c.overlay0};
        background: transparent;
      }

      #workspaces button.active,
      #workspaces button.focused {
        color: ${c.mauve};
      }

      #workspaces button:hover {
        box-shadow: none;
        text-shadow: none;
        background: transparent;
      }

      #window {
        color: ${c.subtext1};
      }

      /* No empty pill when the workspace has no window */
      window#waybar.empty #window {
        background: transparent;
        border: none;
        padding: 0;
      }

      #clock {
        color: ${c.blue};
      }

      #pulseaudio {
        color: ${c.yellow};
      }

      #cpu {
        color: ${c.green};
      }

      #memory {
        color: ${c.teal};
      }

      #temperature {
        color: ${c.red};
      }

      #tray,
      #custom-control-center {
        color: ${c.text};
      }

      #tray > .passive {
        opacity: 0.6;
      }

      #tray > .needs-attention {
        color: ${c.red};
      }

      #tray menu {
        background: ${c.base};
        color: ${c.text};
        border-radius: 8px;
        padding: 8px;
      }

      #clock:hover,
      #pulseaudio:hover,
      #cpu:hover,
      #memory:hover,
      #tray:hover,
      #temperature:hover,
      #custom-control-center:hover {
        background-color: ${c.surface0};
      }
    '';
  };
}
