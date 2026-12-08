{
  pkgs,
  lib,
  ...
}:
let
  resurrectScripts = "${pkgs.tmuxPlugins.resurrect}/share/tmux-plugins/resurrect/scripts";
  q = command: "\"${lib.escape [ "\"" "\\" ] command}\"";
  cwd = "-c '#{pane_current_path}'";

  cmd = {
    splitDown = "split-window -v ${cwd}";
    splitRight = "split-window -h ${cwd}";
    newWindow = "new-window ${cwd}";
    newSession = "command-prompt -p 'New Session Name:' \"new-session -s '%%'\"";
    renameSession = "command-prompt -I '#S' \"rename-session '%%'\"";
    renameWindow = "command-prompt -I '#W' \"rename-window '%%'\"";
    saveSession = "run-shell '${resurrectScripts}/save.sh'";
    restoreSession = "run-shell '${resurrectScripts}/restore.sh'";
  };

  menuCommand = "display-menu -T ${q "#[align=centre,bold,fg=#cba6f7]  Tmux Menu (Prefix: Alt+Space)  "} -x C -y C ${menu}";

  # All keybindings below trigger after the prefix key (Alt + Space)
  prefixBindings = {
    # Open visual menu by pressing Alt+Space twice (or Alt+Space -> m)
    "M-Space" = menuCommand;
    "m" = menuCommand;

    # Navigation (-r allows pressing arrow keys repeatedly within repeat-time)
    "Left" = "-r select-pane -L";
    "Right" = "-r select-pane -R";
    "Up" = "-r select-pane -U";
    "Down" = "-r select-pane -D";

    # Panes
    "n" = cmd.splitDown;
    "p" = cmd.splitRight;
    "x" = "kill-pane";
    "f" = "resize-pane -Z";

    # Windows / Tabs
    "t" = cmd.newWindow;
    "," = cmd.renameWindow;
    "q" = "kill-window";

    # Sessions & Resurrect (Alt+Space -> key)
    "s" = "choose-tree -sZ";
    "w" = cmd.newSession;
    "r" = cmd.renameSession;
    "d" = "detach-client";
    "S" = cmd.saveSession;
    "R" = cmd.restoreSession;

    # Copy Mode
    "v" = "copy-mode";

    # Resizing (-r allows holding/repeating Shift+Arrow keys)
    "S-Left" = "-r resize-pane -L 5";
    "S-Right" = "-r resize-pane -R 5";
    "S-Up" = "-r resize-pane -U 5";
    "S-Down" = "-r resize-pane -D 5";
  }
  // lib.listToAttrs (
    lib.genList (
      i:
      let
        n = toString (i + 1);
      in
      lib.nameValuePair "${n}" "select-window -t ${n}"
    ) 9
  );

  mkBind =
    key: val:
    if lib.hasPrefix "-r " val then
      "bind -r ${key} ${q (lib.removePrefix "-r " val)}"
    else
      "bind ${key} ${q val}";

  prefixBinds = lib.concatStringsSep "\n" (lib.mapAttrsToList mkBind prefixBindings);

  header = color: title: "${q "#[fg=${color}]── ${title} ──"} \"\" \"\"";
  item =
    label: key: command:
    "${q label} ${key} ${q command}";
  separator = "\"\"";
  menu = lib.concatStringsSep " \\\n        " [
    (header "#a6e3a1" "PANES")
    (item "Split Vertical (p)" "p" cmd.splitRight)
    (item "Split Horizontal (n)" "n" cmd.splitDown)
    (item "Zoom / Unzoom Pane (f)" "f" "resize-pane -Z")
    (item "Close Pane (x)" "x" "kill-pane")
    separator
    (header "#89b4fa" "TABS / WINDOWS")
    (item "New Tab (t)" "t" cmd.newWindow)
    (item "Rename Tab (,)" "," cmd.renameWindow)
    (item "Close Tab (q)" "q" "kill-window")
    separator
    (header "#f9e2af" "SESSIONS")
    (item "Switch Session (s)" "s" "choose-tree -sZ")
    (item "New Session (w)" "w" cmd.newSession)
    (item "Rename Session (r)" "r" cmd.renameSession)
    (item "Detach Session (d)" "d" "detach-client")
    (item "Save Session (S)" "S" cmd.saveSession)
    (item "Restore Session (R)" "R" cmd.restoreSession)
    separator
    (header "#f38ba8" "OTHER")
    (item "Copy Mode (v)" "v" "copy-mode")
    (item "Exit Menu (Esc)" "Escape" "")
  ];
in
{
  programs.tmux = {
    enable = true;
    prefix = "M-Space";
    mouse = true;
    baseIndex = 1;
    escapeTime = 0;
    historyLimit = 50000;
    keyMode = "emacs";
    terminal = "tmux-256color";

    plugins = with pkgs.tmuxPlugins; [
      {
        plugin = catppuccin;
        extraConfig = ''
          set -g @catppuccin_flavor 'mocha'
          set -g @catppuccin_window_status_style "rounded"
          set -g @catppuccin_window_text " #W "
          set -g @catppuccin_window_current_text "  #[bold]#W  "
          set -g @catppuccin_date_time_text "%H:%M %d-%m-%Y"
          set -g @catppuccin_session_color "#{E:@thm_green}"
        '';
      }
      yank
      {
        plugin = resurrect;
        extraConfig = ''
          set -g @resurrect-processes 'nvim'
          set -g @resurrect-capture-pane-contents 'on'
        '';
      }
      {
        plugin = continuum;
        extraConfig = ''
          set -g @continuum-restore 'on'
          set -g @continuum-save-interval '15'
        '';
      }
    ];

    extraConfig = ''
      # Unbind default Ctrl+b so Alt+Space is the sole prefix
      unbind C-b

      set -g extended-keys on
      set -as terminal-features 'xterm*:extkeys'
      set -as terminal-features 'alacritty*:extkeys'
      set -as terminal-features '*:RGB'

      set -g renumber-windows on
      set -g status-position top
      set -g repeat-time 400

      set -g status-left ""
      set -g status-right-length 100
      set -g status-right "#{E:@catppuccin_status_directory}#{E:@catppuccin_status_session}#{E:@catppuccin_status_date_time}"

      ${prefixBinds}

      set -g menu-style "bg=#1e1e2e,fg=#cdd6f4"
      set -g menu-selected-style "bg=#89b4fa,fg=#1e1e2e,bold"
      set -g menu-border-style "fg=#89b4fa"
      set -g menu-border-lines "rounded"
    '';
  };
}
