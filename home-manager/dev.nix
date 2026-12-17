{ pkgs, ... }:
let
  runtimes = with pkgs; [
    uv
    bun
    nodejs
  ];

  devTools = with pkgs; [
    nixd
    nixfmt
    vtsls
    biome
    ruff
    ty
    shfmt
    taplo
    emmet-language-server
  ];

  rustToolchain = pkgs.symlinkJoin {
    name = "rust-toolchain";
    paths = with pkgs; [
      cargo
      rustc
      clippy
      rustfmt
      rust-analyzer
    ];
  };

  rustExtras = with pkgs; [
    bacon
    cargo-nextest
    cargo-expand
    cargo-audit
    cargo-deny
    cargo-machete
  ];
in
{
  home.packages = [
    pkgs.gcc
    rustToolchain
  ]
  ++ rustExtras
  ++ runtimes
  ++ devTools;

  home.sessionPath = [
    "$HOME/.bun/bin"
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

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
        ];
        formatter = {
          indentStyle = "space";
          indentWidth = 2;
        };
      }
    ];
  };

  # Global cargo settings. `[profile]` in a config file overrides every project's Cargo.toml.
  # For full debuginfo in one build: CARGO_PROFILE_DEV_DEBUG=full cargo build
  home.file.".cargo/config.toml".text = ''
    [profile.dev]
    # Line tables only: backtraces keep file:line, but there is far less debuginfo to
    # generate and link. Debuggers (gdb/lldb) lose local variables.
    debug = "line-tables-only"
  '';
}
