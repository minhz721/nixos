{
  inputs,
  pkgs,
  pkgsUnstable,
  ...
}:
let
  pick =
    names:
    builtins.filter (p: p != null) (
      map (
        n:
        pkgsUnstable.vimPlugins.${n}
          or (builtins.trace "nvim-wrapper: vimPlugins.${n} not found, skipped" null)
      ) names
    );

  grammars = [
    "bash"
    "css"
    "comment"
    "diff"
    "dockerfile"
    "fish"
    "git_config"
    "gitcommit"
    "gitignore"
    "html"
    "javascript"
    "jsdoc"
    "json"
    "jsonc"
    "kdl"
    "lua"
    "luadoc"
    "markdown"
    "markdown_inline"
    "nix"
    "python"
    "query"
    "rust"
    "toml"
    "tsx"
    "typescript"
    "vim"
    "vimdoc"
    "yaml"
  ];

  treesitterWithGrammars = pkgsUnstable.vimPlugins.nvim-treesitter.withPlugins (
    p: builtins.filter (g: g != null) (map (n: p.${n} or null) grammars)
  );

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

  runtimes = with pkgsUnstable; [
    uv
    bun
    nodejs
  ];

  # LSP servers & formatters (installed in the user profile, so Neovim finds
  # them on the normal PATH).
  devTools = with pkgsUnstable; [
    nixfmt
    vtsls
    biome
    ruff
    ty
    shfmt
    taplo
    emmet-language-server
  ];

  editorOnlyTools = with pkgsUnstable; [
    stylua
  ];

  nvimPath = pkgsUnstable.lib.makeBinPath editorOnlyTools;

  nvimWrapped = inputs.nix-wrapper-modules.wrappers.neovim.wrap {
    pkgs = pkgsUnstable;
    binName = "nvim";
    settings = {
      aliases = [ "vim" ];
      config_directory = ./.;
    };
    specs = {
      startup = {
        lazy = false;
        data = [
          treesitterWithGrammars
        ]
        ++ pick [
          "vscode-nvim"
          "mini-nvim"
          "snacks-nvim"
          "nvim-treesitter-textobjects"
        ];
      };
      optional = {
        lazy = true;
        data = pick [
          # BufRead / BufNewFile
          "conform-nvim"
          "nvim-ts-autotag"
          "ts-comments-nvim"
          "rainbow-delimiters-nvim"

          # InsertEnter
          "blink-cmp"
          "friendly-snippets"

          # VeryLazy / On-demand
          "which-key-nvim"
          "render-markdown-nvim"
          "grug-far-nvim"
          "fzf-lua"
          "oil-nvim"

          # IDE / Rust
          "rustaceanvim"
          "crates-nvim"
        ];
      };
    };

    # Neovim-only tools appended to its PATH (suffix: the system / direnv
    # versions still win).
    suffixVar = [
      {
        data = [
          "PATH"
          ":"
          nvimPath
        ];
      }
    ];
  };

in
{
  home.packages = [
    nvimWrapped
    rustToolchain
    pkgs.gcc
    pkgs.bruno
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

  # Fallback Biome config, used by conform.lua when a project has no biome.json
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
