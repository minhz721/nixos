{ user, ... }:

{
  imports = [
    ./shell.nix
    ./apps.nix
    ./gtk.nix
    ./thorium.nix
    ./ghostty.nix
    ./alacritty.nix
    ./nvim
    ./fuzzel
    ./sway.nix
    ./waybar.nix
    ./sublime-text.nix
    ./pcmanfm.nix
    ./tmux.nix
  ];

  home.username = user;
  home.homeDirectory = "/home/${user}";
  programs.home-manager.enable = true;
  manual.manpages.enable = false;
  home.stateVersion = "26.11";
}
