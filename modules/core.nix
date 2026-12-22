{
  config,
  pkgs,
  user,
  ...
}:

{
  # Bootloader
  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 5;
      editor = false;
    };
    efi.canTouchEfiVariables = true;
    # Default is 5 seconds. Hold Space during boot to get the menu.
    timeout = 1;
  };

  # Timezone & Locales
  time.timeZone = "Asia/Ho_Chi_Minh";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # User Account & Default Fish Shell
  programs.fish.enable = true;

  users.users.${user} = {
    isNormalUser = true;
    description = user;
    shell = pkgs.fish;
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "libvirtd"
    ];
  };

  documentation = {
    nixos.enable = false;
    doc.enable = false;
    info.enable = false;
    man.cache.enable = false;
  };

  # Cap the journal so it does not grow without bound.
  services.journald.settings.Journal = {
    SystemMaxUse = "500M";
    MaxRetentionSec = "2week";
  };

  # Nix Helper (nh) & Automated GC
  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "${config.users.users.${user}.home}/nixos";
  };
}
