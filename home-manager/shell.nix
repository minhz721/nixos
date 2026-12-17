{ pkgs, ... }:

{
  home.packages = with pkgs; [
    ripgrep
    curl
    yq
    bottom
    lazydocker
    lazygit
    lazysql
  ];

  home.sessionVariables = {
    EDITOR = "ms";
    VISUAL = "ms";
  };

  # Eza
  programs.eza = {
    enable = true;
    enableFishIntegration = true;
  };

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
      # preview directories with eza, Ctrl+/ toggles the preview, Ctrl+O opens in mitos.
      set -g fzf_fd_opts --hidden
      set -g fzf_preview_dir_cmd eza --all --color=always
      set -g fzf_directory_opts --bind "ctrl-/:toggle-preview" --bind "ctrl-o:execute(ms {} &> /dev/tty)"
    '';

    plugins = with pkgs.fishPlugins; [
      {
        name = "done";
        src = done.src;
      }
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
      {
        name = "puffer";
        src = puffer.src;
      }
      {
        name = "bass";
        src = bass.src;
      }
    ];

    shellAliases = {
      # ls, ll and lt are already provided by programs.eza
      la = "eza -la";
      l = "eza -lah --git --icons";

      lg = "lazygit";
      ld = "lazydocker";
      lsql = "lazysql";

      rebuild = "sudo nixos-rebuild switch --flake";
      flake-update = "nix flake update";
      nix-clean = "sudo nix-collect-garbage -d";
      nhos = "nh os switch";
      nhca = "nh clean all";

      vi = "ms";
      vim = "ms";
      hx = "ms";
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
      color.ui = "auto";
    };
  };
}
