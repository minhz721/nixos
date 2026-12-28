{
  inputs,
  pkgs,
  ...
}:
let
  # Neovim 0.13 and its plugins come from nixos-unstable, so plugin versions match the editor.
  upkgs = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
  };

  pick =
    names:
    builtins.filter (p: p != null) (
      map (
        n: upkgs.vimPlugins.${n} or (builtins.trace "nvim-wrapper: vimPlugins.${n} not found, skipped" null)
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

  treesitterWithGrammars = upkgs.vimPlugins.nvim-treesitter.withPlugins (
    p: builtins.filter (g: g != null) (map (n: p.${n} or null) grammars)
  );

  editorOnlyTools = with pkgs; [
    stylua
  ];

  nvimPath = pkgs.lib.makeBinPath editorOnlyTools;

  nvimWrapped = inputs.nix-wrapper-modules.wrappers.neovim.wrap {
    pkgs = upkgs;
    package = upkgs.neovim-unwrapped;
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
          "plenary-nvim" # library used by yazi.nvim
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
          "fff-nvim"
          "yazi-nvim"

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
  ];
}
