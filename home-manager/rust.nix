{ pkgs, ... }:
let
  toolchain = pkgs.symlinkJoin {
    name = "rust-toolchain";
    paths = with pkgs; [
      cargo
      rustc
      clippy
      rustfmt
      rust-analyzer
    ];
  };

  extras = with pkgs; [
    bacon
    cargo-nextest
    cargo-expand
    cargo-audit
    cargo-deny
    cargo-machete
  ];
in
{
  # rustc links through `cc`; gcc comes from nvim/default.nix.
  home.packages = [ toolchain ] ++ extras;

  # Global cargo settings. `[profile]` in a config file overrides every project's Cargo.toml.
  # For full debuginfo in one build: CARGO_PROFILE_DEV_DEBUG=full cargo build
  home.file.".cargo/config.toml".text = ''
    [profile.dev]
    # Line tables only: backtraces keep file:line, but there is far less debuginfo to
    # generate and link. Debuggers (gdb/lldb) lose local variables.
    debug = "line-tables-only"
  '';
}
