{ user, ... }:

{
  imports = [
    ./shell.nix
    ./apps.nix
    ./gtk.nix
    ./thorium.nix
    ./dev.nix
    ./fuzzel
    ./sway.nix
    ./waybar.nix
    ./sublime-text.nix
    ./thunar.nix
    ./tmux.nix
    ./nvim
    ./foot.nix
    ./misterdownloadmanager.nix
  ];

  home.username = user;
  home.homeDirectory = "/home/${user}";
  programs.home-manager.enable = true;
  manual.manpages.enable = false;
  # Same reason as documentation.man.generateCaches in modules/core.nix: skip the slow
  # man-db cache build on every switch.
  programs.man.generateCaches = false;
  home.stateVersion = "26.11";
}
