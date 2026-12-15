# Shared theme: the single place where colors are defined.
#
# This is a plain attribute set (not a NixOS / Home Manager module). flake.nix imports it and
# passes it to every module as the `theme` argument, so a module uses it like this:
#
#   { theme, ... }:
#   let
#     c = theme.colors;
#   in
#   {
#     background = c.base;                          # "#1e1e2e"
#     background = "${c.base}ff";                   # with alpha: "#1e1e2eff"
#     background = "${theme.bare c.base}dd";        # without "#": "1e1e2edd" (fuzzel)
#     outer_color = "rgba(${theme.bare c.mauve}ff)"; # hyprlock
#   }
#
# To change the look (another Catppuccin flavor, or your own colors), edit the values here.
{
  name = "catppuccin-mocha";

  colors = {
    rosewater = "#f5e0dc";
    flamingo = "#f2cdcd";
    pink = "#f5c2e7";
    mauve = "#cba6f7";
    red = "#f38ba8";
    maroon = "#eba0ac";
    peach = "#fab387";
    yellow = "#f9e2af";
    green = "#a6e3a1";
    teal = "#94e2d5";
    sky = "#89dceb";
    sapphire = "#74c7ec";
    blue = "#89b4fa";
    lavender = "#b4befe";

    text = "#cdd6f4";
    subtext1 = "#bac2de";
    subtext0 = "#a6adc8";
    overlay2 = "#9399b2";
    overlay1 = "#7f849c";
    overlay0 = "#6c7086";
    surface2 = "#585b70";
    surface1 = "#45475a";
    surface0 = "#313244";
    base = "#1e1e2e";
    mantle = "#181825";
    crust = "#11111b";
  };

  # "#rrggbb" -> "rrggbb", for programs that want colors without the leading "#".
  bare = color: builtins.substring 1 6 color;
}
