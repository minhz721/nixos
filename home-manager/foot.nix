{ pkgs, ... }:

{
  programs.foot = {
    enable = true;
    server.enable = true;
    settings = {
      main = {
        term = "xterm-256color";
        font = "Maple Mono NF:size=11";
        dpi-aware = "no";
        pad = "8x8 center";
        selection-target = "clipboard";
      };

      colors-dark = {
        alpha = 0.8;
        foreground = "d4d4d4";
        background = "1e1e1e";
        regular0 = "000000";
        regular1 = "cd3131";
        regular2 = "0dbc79";
        regular3 = "e5e510";
        regular4 = "2472c8";
        regular5 = "bc3fbc";
        regular6 = "11a8cd";
        regular7 = "e5e5e5";
        bright0 = "666666";
        bright1 = "f14c4c";
        bright2 = "23d18b";
        bright3 = "f5f543";
        bright4 = "3b8eea";
        bright5 = "d670d6";
        bright6 = "29b8db";
        bright7 = "e5e5e5";
        selection-foreground = "ffffff";
        selection-background = "264f78";
      };

      key-bindings = {
        clipboard-paste = "Control+v Control+Shift+v XF86Paste";
      };
    };
  };
}
