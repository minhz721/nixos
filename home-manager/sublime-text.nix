{
  pkgsUnstable,
  config,
  inputs,
  ...
}:
{
  home.packages = with pkgsUnstable; [
    sublime4
  ];

  xdg.configFile = {
    "sublime-text/Packages/LSP" = {
      source = inputs.sublime-lsp;
      recursive = true;
    };
    "sublime-text/Packages/Formatter" = {
      source = inputs.sublime-formatter;
      recursive = true;
    };
    "sublime-text/Packages/Nix" = {
      source = inputs.sublime-nix;
      recursive = true;
    };
    "sublime-text/Packages/Dracula Color Scheme" = {
      source = inputs.sublime-dracula;
      recursive = true;
    };

    "stylua/stylua.toml".text = ''
      indent_type = "Spaces"
      indent_width = 2
      column_width = 100
    '';

    "sublime-text/Packages/User/Preferences.sublime-settings".text = builtins.toJSON {
      theme = "Adaptive.sublime-theme";
      color_scheme = "Packages/Dracula Color Scheme/Dracula.tmTheme";
      font_face = "Maple Mono NF";
      font_size = 11;
      font_options = [
        "gray_antialias"
        "subpixel_antialias"
      ];
      tab_size = 2;
      translate_tabs_to_spaces = true;
      ensure_newline_at_eof_on_save = true;
      trim_trailing_white_space_on_save = "all";
      hardware_acceleration = "opengl";
      word_wrap = false;
    };

    "sublime-text/Packages/User/LSP.sublime-settings".text = builtins.toJSON {
      show_diagnostics_panel_on_save = 0;
      lsp_format_on_save = true;
      clients = {
        rust-analyzer = {
          enabled = true;
          command = [ "rust-analyzer" ];
          selector = "source.rust";
        };
        vtsls = {
          enabled = true;
          command = [
            "vtsls"
            "--stdio"
          ];
          selector = "source.ts | source.tsx | source.js | source.jsx";
        };
        ty = {
          enabled = true;
          command = [
            "ty"
            "server"
          ];
          selector = "source.python";
        };
        ruff = {
          enabled = true;
          command = [
            "ruff"
            "server"
          ];
          selector = "source.python";
        };
        taplo = {
          enabled = true;
          command = [
            "taplo"
            "lsp"
            "stdio"
          ];
          selector = "source.toml";
        };
      };
    };

    "sublime-text/Packages/User/Formatter.sublime-settings".text = builtins.toJSON {
      debug = false;
      format_on_save = true;
      formatters = {
        nixfmt = {
          enabled = true;
          format_on_save = true;
          syntaxes = [ "nix" ];
          executable_path = [ "nixfmt" ];
          args = [ ];
        };
        biome = {
          enabled = true;
          format_on_save = true;
          syntaxes = [
            "yaml"
            "json"
            "jsonc"
            "javascript"
            "typescript"
            "html"
            "css"
          ];
          interpreter_path = [ ];
          executable_path = [ "biome" ];
          args = [
            "format"
            "--stdin-file-path"
            "$file"
          ];
        };
        shfmt = {
          enabled = true;
          format_on_save = true;
          syntaxes = [
            "shellscript"
            "bash"
          ];
          executable_path = [ "shfmt" ];
          args = [
            "-i"
            "0"
          ];
        };
        stylua = {
          enabled = true;
          format_on_save = true;
          syntaxes = [ "lua" ];
          executable_path = [ "stylua" ];
          args = [
            "--config-path"
            "${config.xdg.configHome}/stylua/stylua.toml"
            "-"
          ];
        };
      };
    };
  };
}
