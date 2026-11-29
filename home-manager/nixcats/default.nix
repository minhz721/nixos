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
        pkgsUnstable.vimPlugins.${n} or (builtins.trace "nixcats: vimPlugins.${n} not found, skipped" null)
      ) names
    );

  grammars = [
    "bash"
    "css"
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
    "regex"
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
in
{
  imports = [
    inputs.nixCats.homeModule
  ];

  config.nixCats = {
    enable = true;
    packageNames = [ "nvim" ];

    # Neovim config root: init.lua at the root, modules under lua/.
    luaPath = ./.;

    categoryDefinitions.replace = _: {
      # Core UI plugins loaded immediately at startup
      startupPlugins = {
        general = [
          treesitterWithGrammars
        ]
        ++ pick [
          "vscode-nvim"
          "mini-nvim"
          "snacks-nvim"
        ];
      };

      # Lazy-loaded plugins (BufRead, InsertEnter, VeryLazy, FileType)
      optionalPlugins = {
        general = pick [
          # BufRead / BufNewFile
          "gitsigns-nvim"
          "nvim-lspconfig"
          "conform-nvim"
          "nvim-lint"
          "nvim-ts-autotag"
          "ts-comments-nvim"
          "todo-comments-nvim"
          "rainbow-delimiters-nvim"

          # InsertEnter
          "blink-cmp"
          "friendly-snippets"

          # VeryLazy / On-demand
          "which-key-nvim"
          "render-markdown-nvim"
        ];

        ide = pick [
          "rustaceanvim"
          "crates-nvim"
        ];

        extras = pick [
          "nvim-treesitter-textobjects"
        ];
      };

      lspsAndRuntimeDeps = {
        general = with pkgsUnstable; [
          # LSP servers
          nil
          vtsls
          biome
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
          curl
        ];
      };

    };

    packageDefinitions.replace = {
      nvim = { ... }: {
        settings = {
          aliases = [ "vim" ];
        };

        categories = {
          general = true;
          ide = true;
          extras = true;
        };
      };
    };
  };
}
