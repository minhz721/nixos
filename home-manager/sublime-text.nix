{
  pkgs,
  config,
  inputs,
  ...
}:
{
  home.packages = with pkgs; [
    sublime4
  ];

  xdg.configFile = {
    "sublime-text/Packages/Fmt" = {
      source = inputs.sublime-fmt;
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
      tab_size = 2;
      translate_tabs_to_spaces = true;
      trim_trailing_white_space_on_save = "all";
      hardware_acceleration = "opengl";
    };

    "sublime-text/Packages/User/Fmt.sublime-settings".text = builtins.toJSON {
      format_on_save = true;
      rules = [
        {
          selector = "source.nix";
          cmd = [
            "${pkgs.nixfmt}/bin/nixfmt"
            "-"
          ];
        }
        {
          selector = "source.rust";
          cmd = [
            "${pkgs.rustfmt}/bin/rustfmt"
            "--edition"
            "2024"
          ];
        }
        {
          selector = "source.python";
          cmd = [
            "${pkgs.ruff}/bin/ruff"
            "format"
            "--stdin-filename"
            "$file"
            "-"
          ];
        }
        {
          selector = "source.toml";
          cmd = [
            "${pkgs.taplo}/bin/taplo"
            "format"
            "-"
          ];
        }
        {
          selector = "source.lua";
          cmd = [
            "${pkgs.stylua}/bin/stylua"
            "--config-path"
            "${config.xdg.configHome}/stylua/stylua.toml"
            "-"
          ];
        }
        {
          selector = "source.shell";
          cmd = [
            "${pkgs.shfmt}/bin/shfmt"
            "-i"
            "0"
          ];
        }
        {
          selector = "source.json | source.yaml | source.js | source.jsx | source.ts | source.tsx | text.html | source.css";
          cmd = [
            "${pkgs.biome}/bin/biome"
            "format"
            "--stdin-file-path"
            "$file"
          ];
        }
      ];
    };
  };
}
