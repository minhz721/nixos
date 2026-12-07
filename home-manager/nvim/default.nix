{
  inputs,
  pkgs,
  ...
}:
let
  pick =
    names:
    builtins.filter (p: p != null) (
      map (
        n: pkgs.vimPlugins.${n} or (builtins.trace "nvim-wrapper: vimPlugins.${n} not found, skipped" null)
      ) names
    );

  grammars = [
    "bash"
    "css"
    "comment"
    "diff"
    "dockerfile"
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

  treesitterWithGrammars = pkgs.vimPlugins.nvim-treesitter.withPlugins (
    p: builtins.filter (g: g != null) (map (n: p.${n} or null) grammars)
  );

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

  runtimes = with pkgs; [
    uv
    bun
    nodejs
  ];

  devTools = with pkgs; [
    nixfmt
    vtsls
    biome
    ruff
    ty
    shfmt
    taplo
    emmet-language-server
  ];

  editorOnlyTools = with pkgs; [
    stylua
  ];

  nvimPath = pkgs.lib.makeBinPath editorOnlyTools;

  nvimWrapped = inputs.nix-wrapper-modules.wrappers.neovim.wrap {
    pkgs = pkgs;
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
        ];
      };
      optional = {
        lazy = true;
        data = pick [
          # BufRead / BufNewFile
          "conform-nvim"
          "nvim-ts-autotag"
          "rainbow-delimiters-nvim"

          # InsertEnter
          "blink-cmp"
          "friendly-snippets"

          # VeryLazy / On-demand
          "which-key-nvim"
          "render-markdown-nvim"
          "grug-far-nvim"
          "fzf-lua"
          "nvim-tree-lua"
          "flash-nvim"

          # IDE / Rust
          "rustaceanvim"
          "crates-nvim"
        ];
      };
    };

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
