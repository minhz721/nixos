{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  # ── languages.toml building blocks ────────────────────────────────────────
  quote = s: "\"${s}\"";
  servers = names: "[${lib.concatMapStringsSep ", " quote names}]";
  tabIndent = ''indent = { tab-width = 4, unit = "\t" }'';
  spaces4 = ''indent = { tab-width = 4, unit = "    " }'';
  spaces2 = ''indent = { tab-width = 2, unit = "  " }'';
  # Biome finds the project's biome.json, else ~/.config/biome/biome.json.
  biomeFormatter = ''formatter = { command = "biome", args = ["format", "--stdin-file-path", "%{buffer_name}"] }'';

  # A language that is formatted with Biome and indented with tabs.
  biomeLanguage = name: names: ''
    [[language]]
    name = "${name}"
    language-servers = ${servers names}
    auto-format = true
    ${tabIndent}
    ${biomeFormatter}
  '';
in
{
  home.packages = [
    inputs.mitos.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  xdg.configFile."mitos/config.toml".text = ''
    theme = "dark_plus"

    [terminal]
    true-color = true

    [editor]
    line-number = "relative"

    [editor.cursor]
    highlight-line = true

    [editor.statusline.mode]
    color = true
    normal = "NORMAL"
    insert = "INSERT"
    select = "SELECT"

    [editor.completion]
    trigger-delay = 5

    [editor.inline-completion]
    trigger-delay = 10

    [editor.files.auto-save]
    focus-lost = true
    after-delay.enable = true

    [editor.bufferline]
    show = "multiple"

    [editor.indent-guides]
    render = true

    [editor.soft-wrap]
    enable = true

    [editor.rainbow-brackets]
    enable = true

    [editor.lsp]
    progress.enable = true
    inlay-hints.enable = true

    [editor.diagnostics.inline]
    max-diagnostics = 5

    # ── Keys ────────────────────────────────────────────────────────────────
    # No Ctrl+V bindings: foot grabs it for paste.
    [keys.normal]
    i = "append_mode"
    tab = ":buffer-next"
    "S-tab" = ":buffer-previous"
    "C-a" = "select_all"
    "C-s" = [":write", "normal_mode"]
    "C-c" = ":clipboard-yank"
    "C-A-down" = ["goto_line_start", "extend_line_below", "yank", "paste_after"]
    "C-A-up" = ["goto_line_start", "extend_line_below", "yank", "paste_before"]
    "C-z" = "undo"
    "C-S-z" = "redo"
    "C-x" = ["goto_line_start", "extend_to_line_bounds", ":clipboard-yank", "delete_selection"]
    "A-down" = "move_lines_down"
    "A-up" = "move_lines_up"

    # Leader = ","
    [keys.normal.","]
    label = "Leader"
    space = "file_picker"
    w = ":write"
    q = ":quit"
    "/" = "toggle_comments"
    e = "file_explorer_in_current_buffer_directory"

    [keys.normal.",".b]
    label = "Buffers"
    b = "buffer_picker"
    d = ":buffer-close"
    o = ":buffer-close-others"
    a = ":buffer-close-all"

    [keys.normal.",".f]
    label = "Find"
    f = "file_picker"
    g = "search_picker_in_current_working_directory"
    b = "buffer_picker"
    s = "lsp_or_syntax_symbol_picker"
    S = "lsp_or_syntax_workspace_symbol_picker"
    d = "diagnostics_picker"
    D = "workspace_diagnostics_picker"
    C = "command_palette"
    R = "last_picker"

    [keys.normal.",".c]
    label = "Code / Format"
    f = ":format"
    a = "code_action"

    [keys.normal.",".r]
    label = "Rename / Reload"
    n = "rename_symbol"
    r = ":reload"

    [keys.normal.",".i]
    label = "Inlay hints"
    h = ":toggle lsp.inlay-hints.enable"

    [keys.normal.",".g]
    label = "Git"
    g = ":sh tmux display-popup -E -w 90%% -h 90%% -d '%sh{pwd}' lazygit"

    # In the buffer picker (,fb), Ctrl-x closes the selected buffer
    [keys.buffer-picker]
    C-x = "close_buffer"

    [keys.insert]
    "C-a" = "select_all"
    "C-s" = [":write", "normal_mode"]
    "C-c" = ":clipboard-yank"
    "C-A-down" = ["normal_mode", "goto_line_start", "extend_line_below", "yank", "paste_after", "insert_mode"]
    "C-A-up" = ["normal_mode", "goto_line_start", "extend_line_below", "yank", "paste_before", "insert_mode"]
    "C-z" = ["normal_mode", "undo", "insert_mode"]
    "C-S-z" = ["normal_mode", "redo", "insert_mode"]
    "C-x" = ["normal_mode", "goto_line_start", "extend_to_line_bounds", ":clipboard-yank", "delete_selection", "insert_mode"]
    "tab" = "insert_tab"
    "S-tab" = "unindent"
    "A-down" = ["normal_mode", "move_lines_down", "insert_mode"]
    "A-up" = ["normal_mode", "move_lines_up", "insert_mode"]

    [keys.select]
    "C-a" = "select_all"
    "C-s" = [":write", "normal_mode"]
    "C-c" = ":clipboard-yank"
    "C-A-down" = ["yank", "paste_after"]
    "C-A-up" = ["yank", "paste_before"]
    "C-z" = "undo"
    "C-S-z" = "redo"
    "C-x" = [":clipboard-yank", "delete_selection"]
    "A-down" = "move_lines_down"
    "A-up" = "move_lines_up"
  '';

  xdg.configFile."mitos/languages.toml".text = ''
    # ── Language servers ────────────────────────────────────────────────────
    [language-server.vtsls]
    command = "vtsls"
    args = ["--stdio"]

    [language-server.vtsls.config.vtsls]
    autoUseWorkspaceTsdk = true
    experimental.completion.enableServerSideFuzzyMatch = true

    [language-server.vtsls.config.typescript.inlayHints]
    parameterNames.enabled = "literals"
    functionLikeReturnTypes.enabled = true

    [language-server.vtsls.config.javascript.inlayHints]
    parameterNames.enabled = "literals"
    functionLikeReturnTypes.enabled = true

    # Same as nvim: the Biome server only starts in projects with a biome.json.
    [language-server.biome]
    command = "biome"
    args = ["lsp-proxy"]
    required-root-patterns = ["biome.json", "biome.jsonc"]

    [language-server.emmet-lsp]
    command = "emmet-language-server"
    args = ["--stdio"]

    [language-server.emmet-lsp.config]
    showAbbreviationSuggestions = true
    showExpandedAbbreviation = "always"
    showSuggestionsAsSnippets = true

    [language-server.emmet-lsp.config.includeLanguages]
    jsx = "javascriptreact"
    tsx = "typescriptreact"

    [language-server.ty]
    command = "ty"
    args = ["server"]

    [language-server.ruff]
    command = "ruff"
    args = ["server"]

    [language-server.taplo]
    command = "taplo"
    args = ["lsp", "stdio"]

    [language-server.rust-analyzer.config]
    check = { command = "clippy", extraArgs = ["--all-targets"] }
    # targetDir: background checks do not block a manual `cargo build`.
    cargo = { allFeatures = true, buildScripts.enable = true, targetDir = true }
    procMacro.enable = true

    [language-server.rust-analyzer.config.inlayHints]
    bindingModeHints.enable = true
    closingBraceHints.enable = true
    closureReturnTypeHints.enable = "with_block"
    discriminantHints.enable = "fieldless"
    lifetimeElisionHints.enable = "skip_trivial"
    typeHints.enable = true

    # ── Languages formatted with Biome (tabs) ───────────────────────────────
    ${biomeLanguage "typescript" [
      "vtsls"
      "biome"
    ]}
    ${biomeLanguage "tsx" [
      "vtsls"
      "biome"
      "emmet-lsp"
    ]}
    ${biomeLanguage "javascript" [
      "vtsls"
      "biome"
    ]}
    ${biomeLanguage "jsx" [
      "vtsls"
      "biome"
      "emmet-lsp"
    ]}
    ${biomeLanguage "css" [
      "biome"
      "emmet-lsp"
    ]}
    ${biomeLanguage "json" [ "biome" ]}
    ${biomeLanguage "jsonc" [ "biome" ]}
    ${biomeLanguage "html" [ "emmet-lsp" ]}

    # ── Other languages ─────────────────────────────────────────────────────
    [[language]]
    name = "yaml"
    auto-format = true
    ${spaces2}
    ${biomeFormatter}

    [[language]]
    name = "bash"
    auto-format = true
    ${tabIndent}
    formatter = { command = "shfmt", args = ["-i", "0"] }

    [[language]]
    name = "python"
    language-servers = ["ty", "ruff"]
    auto-format = true
    code-actions-on-save = ["source.organizeImports"]
    ${spaces4}
    formatter = { command = "ruff", args = ["format", "--stdin-filename", "%{buffer_name}", "-"] }

    # No external formatter: rust-analyzer formats through rustfmt with the
    # project's edition (a bare `rustfmt` on stdin assumes edition 2015).
    [[language]]
    name = "rust"
    language-servers = ["rust-analyzer"]
    auto-format = true
    ${spaces4}

    [[language]]
    name = "nix"
    language-servers = []
    auto-format = true
    ${spaces2}
    formatter = { command = "nixfmt" }

    [[language]]
    name = "toml"
    language-servers = ["taplo"]
    auto-format = true
    ${spaces2}
    formatter = { command = "taplo", args = ["fmt", "-"] }

    [[language]]
    name = "lua"
    auto-format = true
    ${spaces2}
    formatter = { command = "stylua", args = ["--indent-type", "Spaces", "--indent-width", "2", "-"] }
  '';
}
