{ theme, ... }:
let
  c = theme.colors;
  inherit (theme) bare;
in
{
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "Maple Mono NF:size=13";
        dpi-aware = "yes";
        icon-theme = "Papirus-Dark";
        # Same terminal as sway.nix (Ghostty is not imported, so `ghostty -e` would fail).
        terminal = "alacritty -e";
        lines = 10;
        width = 35;
        horizontal-pad = 20;
        vertical-pad = 15;
        inner-pad = 10;
        exit-on-keyboard-focus-loss = false;
        icons-enabled = true;
      };

      # Catppuccin Mocha (accent: blue)
      colors = {
        background = "${bare c.base}dd";
        text = "${bare c.text}ff";
        prompt = "${bare c.subtext1}ff";
        placeholder = "${bare c.overlay1}ff";
        input = "${bare c.text}ff";
        match = "${bare c.blue}ff";
        selection = "${bare c.surface2}ff";
        selection-text = "${bare c.text}ff";
        selection-match = "${bare c.blue}ff";
        counter = "${bare c.overlay1}ff";
        border = "${bare c.blue}ff";
      };

      border = {
        width = 1;
        radius = 10;
      };
    };
  };

  xdg.configFile."fuzzel/scripts" = {
    source = ./scripts;
    recursive = true;
    executable = true;
  };
}
