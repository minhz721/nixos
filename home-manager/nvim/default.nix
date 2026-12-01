{
  inputs,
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

    # Add LSP servers, formatters & CLI tools to Neovim's PATH
    suffixVar = [
      {
        data = [
          "PATH"
          ":"
          (
            with pkgsUnstable;
            lib.makeBinPath [
              # LSP servers
              vtsls
              biome
              fzf
              rust-analyzer
              rustfmt
              vscode-langservers-extracted
              emmet-language-server
              ty
              ruff
              taplo

              # Formatters / CLI tools
              nixfmt
              stylua
              shfmt
              wl-clipboard
              ripgrep
              fd
              git
              lazygit
            ]
          )
        ];
      }
    ];
  };

in
{
  home.packages = [
    nvimWrapped
  ];
}
