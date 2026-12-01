{ pkgs, pkgsUnstable, ... }:

let
  rustToolchain = pkgs.symlinkJoin {
    name = "rust-toolchain";
    paths = with pkgsUnstable; [
      cargo
      rustc
      clippy
      rustfmt
      rust-analyzer
    ];
  };

  rustExtras = with pkgsUnstable; [
    bacon
    cargo-nextest
    cargo-expand
    cargo-audit
    cargo-deny
    cargo-machete
  ];

  cliTools = with pkgsUnstable; [
    lazydocker
    lazygit
    lazysql
    gnumake
  ];

  runtimes = with pkgsUnstable; [
    uv
    bun
    nodejs
  ];

  devTools = with pkgsUnstable; [
    nixfmt
    vtsls
    biome
    ruff
    ty
    shfmt
    taplo
    emmet-language-server
    vscode-langservers-extracted
  ];
in
{
  home.sessionPath = [
    "$HOME/.bun/bin"
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  home.packages = [
    rustToolchain
    pkgs.gcc
    pkgs.bruno
  ]
  ++ rustExtras
  ++ cliTools
  ++ runtimes
  ++ devTools;

  xdg.configFile."biome/biome.json".text = builtins.toJSON {
    formatter = {
      enabled = true;
      indentStyle = "tab";
      indentWidth = 4;
    };
    html.formatter.enabled = true;
    javascript.formatter.semicolons = "always";
    overrides = [
      {
        includes = [
          "**/*.yaml"
          "**/*.yml"
          "**/*.md"
        ];
        formatter = {
          indentStyle = "space";
          indentWidth = 2;
        };
      }
    ];
  };
}
