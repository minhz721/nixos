{
  pkgs,
  lib,
  theme,
  ...
}:
let
  c = theme.colors;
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

  menuCommand = "display-menu -T ${q "#[align=centre,bold,fg=${c.mauve}]  Tmux Menu (Prefix: Alt+Space)  "} -x C -y C ${menu}";

  prefixBindings = {
    # Open visual menu (Alt+Space twice or Alt+Space -> m)
    "M-Space" = menuCommand;
    "m" = menuCommand;

    # Navigation (repeatable)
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

    # Sessions & Resurrect
    "s" = "choose-tree -sZ";
    "w" = cmd.newSession;
    "r" = cmd.renameSession;
    "d" = "detach-client";
    "S" = cmd.saveSession;
    "R" = cmd.restoreSession;

    # Copy Mode
    "v" = "copy-mode";

    # Resizing (repeatable)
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
    (header c.green "PANES")
    (item "Split Vertical (p)" "p" cmd.splitRight)
    (item "Split Horizontal (n)" "n" cmd.splitDown)
    (item "Zoom / Unzoom Pane (f)" "f" "resize-pane -Z")
    (item "Close Pane (x)" "x" "kill-pane")
    separator
    (header c.blue "TABS / WINDOWS")
    (item "New Tab (t)" "t" cmd.newWindow)
    (item "Rename Tab (,)" "," cmd.renameWindow)
    (item "Close Tab (q)" "q" "kill-window")
    separator
    (header c.yellow "SESSIONS")
    (item "Switch Session (s)" "s" "choose-tree -sZ")
    (item "New Session (w)" "w" cmd.newSession)
    (item "Rename Session (r)" "r" cmd.renameSession)
    (item "Detach Session (d)" "d" "detach-client")
    (item "Save Session (S)" "S" cmd.saveSession)
    (item "Restore Session (R)" "R" cmd.restoreSession)
    separator
    (header c.red "OTHER")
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
    keyMode = "vi";
    terminal = "tmux-256color";

    plugins = with pkgs.tmuxPlugins; [
      {
        plugin = yank;
        extraConfig = ''
          # Mouse selection goes to the Wayland CLIPBOARD (Ctrl+V), not PRIMARY (the plugin default).
          set -g @yank_selection_mouse 'clipboard'
        '';
      }
      {
        plugin = resurrect;
        extraConfig = ''
          set -g @resurrect-default-processes 'vi vim emacs man less more tail top htop irssi weechat mutt'
          set -g @resurrect-processes '"~nvim->nvim"'
          set -g @resurrect-capture-pane-contents 'off'
        '';
      }
    ];

    extraConfig = ''
      unbind C-b

      set -g extended-keys on
      set -as terminal-features 'xterm*:extkeys'
      set -as terminal-features '*:RGB'
      set -g focus-events on

      set -g renumber-windows on
      set -g status-position top
      set -g repeat-time 400
      set -g status-interval 5

      set -g status-style "bg=${c.base},fg=${c.text}"
      set -g status-left ""
      set -g status-right-length 100

      # Session pill turns yellow (${c.yellow}) when Alt+Space prefix is active
      set -g status-right "#[fg=${c.blue},bg=${c.surface0}]  #{b:pane_current_path} #{?client_prefix,#[fg=${c.base}#,bg=${c.yellow}#,bold],#[fg=${c.base}#,bg=${c.green}#,bold]}  #S #[fg=${c.text},bg=${c.surface0},nobold]  %H:%M "

      set -g window-status-separator " "
      set -g window-status-format "#[fg=${c.subtext0},bg=${c.surface0}] #I:#W "
      set -g window-status-current-format "#[fg=${c.base},bg=${c.mauve},bold] #I:#W "

      # Pane borders
      set -g pane-border-style "fg=${c.surface0}"
      set -g pane-active-border-style "fg=${c.mauve}"

      # Vi copy-mode bindings. `y` is NOT rebound here on purpose: tmux-yank already binds it
      # to copy-pipe-and-cancel through wl-copy, so the selection reaches the system clipboard.
      bind -T copy-mode-vi v send-keys -X begin-selection
      # Not C-v: foot grabs Ctrl+V for paste before tmux ever sees it.
      bind -T copy-mode-vi M-v send-keys -X rectangle-toggle

      ${prefixBinds}

      set -g menu-style "bg=${c.base},fg=${c.text}"
      set -g menu-selected-style "bg=${c.blue},fg=${c.base},bold"
      set -g menu-border-style "fg=${c.blue}"
      set -g menu-border-lines "rounded"

      # Continuum goes LAST: on load it injects its auto-save into status-right,
      # so anything that sets status-right afterwards would wipe it.
      set -g @continuum-restore 'on'
      set -g @continuum-save-interval '5'
      run-shell ${pkgs.tmuxPlugins.continuum.rtp}
    '';
  };
}
