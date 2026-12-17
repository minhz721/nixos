{ pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    download-buffer-size = 524288000;
    warn-dirty = false; # the flake repo is almost always dirty
    connect-timeout = 5; # fail over quickly when a cache is unreachable
    extra-substituters = [ "https://cachix.org" ];
    extra-trusted-public-keys = [ "helix.cachix.org-1:ejp9KQpR1FBI2onstMQ34yogDm4OgU2ru6lIwPvuCVs=" ];
  };

  # Keep the desktop responsive while a rebuild is running.
  nix.daemonCPUSchedPolicy = "batch";
  nix.daemonIOSchedClass = "idle";

  nix.optimise = {
    automatic = true;
    dates = [ "weekly" ];
  };

  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    # Disk / Filesystem
    ntfs3g
    exfatprogs

    # Core CLI & Archives
    fastfetch

    # System Themes / Icons
    gnome-themes-extra
  ];
}
