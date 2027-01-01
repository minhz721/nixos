{ pkgs, ... }:

{
  home.packages = with pkgs; [
    ripgrep
    lazydocker
    lazygit
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  # Eza
  programs.eza = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.yazi.enable = true;

  # Starship
  programs.starship = {
    enable = true;
    enableFishIntegration = true;

    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$character";

      directory = {
        truncation_length = 3;
        truncate_to_repo = true;
      };

      git_branch = {
        format = "[$branch]($style) ";
      };

      git_status = {
        format = "[$all_status$ahead_behind]($style) ";
      };

      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
      };
    };
  };

  programs.fzf = {
    enable = true;
    enableFishIntegration = false;
    # Plain `fzf` lists files through fd (hidden files too; fd's ignore list below applies).
    defaultCommand = "fd --type f --hidden";
  };

  # Zoxide
  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  # FD
  programs.fd = {
    enable = true;
    # Written to ~/.config/fd/ignore. Folders listed here are skipped even with --hidden;
    # use `fd -I` when you really want to search inside them.
    ignores = [
      ".git/"
      "node_modules/"
      "target/"
      ".venv/"
      "__pycache__/"
      ".direnv/"
      ".mypy_cache/"
      ".ruff_cache/"
      ".cache/"
    ];
  };

  # Bat
  programs.bat.enable = true;

  # JQ
  programs.jq.enable = true;

  # Fish
  programs.fish = {
    enable = true;
    # Do not parse the man pages of every package in home.packages to generate completions:
    # that step is slow and reruns whenever the package set changes. Packages that ship
    # their own completions keep working.
    generateCompletions = false;

    interactiveShellInit = ''
      set fish_greeting

      # fzf.fish: list hidden files (ignored folders come from ~/.config/fd/ignore),
      # preview directories with eza, Ctrl+/ toggles the preview, Ctrl+O opens in nvim.
      set -g fzf_fd_opts --hidden
      set -g fzf_preview_dir_cmd eza --all --color=always
      set -g fzf_directory_opts --bind "ctrl-/:toggle-preview" --bind "ctrl-o:execute(nvim {} &> /dev/tty)"

      # Desktop notification for commands that ran longer than 10 s. Replaces the `done`
      # plugin, which ran swaymsg + jq before EVERY command. Here the focus check only runs
      # for long commands, and the notification is skipped while a foot window has focus.
      function __notify_long --on-event fish_postexec
        set -l last_status $status
        test "$CMD_DURATION" -gt 10000 2>/dev/null; or return
        set -q SWAYSOCK; or return
        swaymsg -t get_tree | jq -e '.. | objects | select(.focused == true) | .app_id | test("^foot")' >/dev/null 2>&1
        and return
        set -l secs (math -s0 "$CMD_DURATION / 1000")
        if test $last_status -ne 0
          notify-send -u critical "Failed ($last_status) after $secs s" "$argv[1]"
        else
          notify-send "Done in $secs s" "$argv[1]"
        end
      end
    '';

    plugins = with pkgs.fishPlugins; [
      {
        name = "fzf-fish";
        src = fzf-fish.src;
      }
      {
        name = "autopair";
        src = autopair.src;
      }
      {
        name = "sponge";
        src = sponge.src;
      }
    ];

    shellAliases = {
      # ls, ll and lt are already provided by programs.eza
      la = "eza -la";
      l = "eza -lah --git --icons";

      lg = "lazygit";
      lzd = "lazydocker";

      flake-update = "nix flake update";
      rebuild = "sudo nixos-rebuild switch --flake";
      nhos = "nh os switch";
      nhup = "nh os switch -u";
      nhca = "nh clean all";

      vi = "nvim";
      bl = "bluetui";
    };

    # Abbreviations
    shellAbbrs = {
      g = "git";
      ga = "git add";
      gaa = "git add --all";
      gcm = "git commit -m";
      gp = "git push";
      gpf = "git push --force-with-lease";
      gst = "git status";
      gl = "git log --oneline --graph --decorate";
      gcan = "git commit --amend --no-edit";
      gpo = "git pull origin";
      gco = "git checkout";

      gs = "git stash";
      gsa = "git stash apply";
      gsl = "git stash list";
      gsp = "git stash pop";
      gsc = "git stash clear";

      # Diff & branches
      gd = "git diff";
      gds = "git diff --staged";
      gb = "git branch";
      gsw = "git switch";
      gswc = "git switch -c";

      # Sync
      gf = "git fetch --prune";
      gpl = "git pull --rebase";
      gcl = "git clone";

      # Merge & rebase
      gm = "git merge";
      gma = "git merge --abort";
      gmt = "git mergetool";
      grb = "git rebase";
      grbc = "git rebase --continue";
      grba = "git rebase --abort";

      # Undo
      grs = "git restore";
      grss = "git restore --staged";
      gundo = "git reset --soft HEAD~1";
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "leomin";
        email = "minhtd721@gmail.com";
      };
      init.defaultBranch = "master";
      push.autoSetupRemote = true;
      # 3-way merge with `git mergetool`; zdiff3 also shows the common base.
      merge = {
        tool = "nvimdiff";
        conflictStyle = "zdiff3";
      };
      mergetool.keepBackup = false;
    };
  };
}
