{ pkgs, user, ... }:

{
  # Firmware & Kernel Tweaks (Ryzen 5 4600G - Zen 2 + Vega 7 iGPU)
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  boot.kernelParams = [
    "usbcore.autosuspend=-1"
    "amd_pstate=active"
  ];

  # Memory & ZRAM Optimization
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  # Commonly recommended values when swap lives in zram (compressed RAM is far faster than disk).
  boot.kernel.sysctl = {
    "vm.swappiness" = 180;
    "vm.page-cluster" = 0;
    "vm.watermark_boost_factor" = 0;
    "vm.watermark_scale_factor" = 125;
  };

  # Storage: TRIM định kỳ cho NVMe/SSD
  services.fstrim.enable = true;

  # Graphics: Vega 7 iGPU
  hardware.amdgpu.initrd.enable = true;
  hardware.graphics = {
    enable = true;
    # enable32Bit = true; # only for Steam / Wine / 32-bit games (pulls a second, 32-bit Mesa stack)
  };

  # Networking & Firewall (LocalSend)
  networking.hostName = user;
  networking.networkmanager.enable = true;
  # NetworkManager turns ModemManager on by default; a desktop without a 4G modem does not need it.
  networking.modemmanager.enable = false;
  # Desktop: nothing needs the network at boot, so don't wait for it.
  systemd.services.NetworkManager-wait-online.enable = false;
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 53317 ];
    allowedUDPPorts = [ 53317 ];
  };

  # Audio (PipeWire)
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa = {
      enable = true;
      # support32Bit = true; # only for 32-bit apps
    };
    pulse.enable = true;
  };

  # Bluetooth & Blueman
  boot.kernelModules = [ "uhid" ];
  hardware.bluetooth = {
    enable = true;
    settings.General = {
      JustWorksRepairing = "confirm";
      Experimental = true;
      KernelExperimental = true;
    };
  };
  # services.blueman.enable = true;

  # Security & Authentication
  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;

  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  # Storage & File Systems
  # udisks2 + gvfs lo automount cho file manager;
  services.udisks2.enable = true;
  services.gvfs.enable = true;
  # The default is gvfs built with GNOME support (online accounts...). pcmanfm only needs
  # trash, mounting and MTP, which the plain build keeps.
  services.gvfs.package = pkgs.gvfs;
  programs.dconf.enable = true;

  # Prevent unintended sleep/shutdown from keyboard knob (Xinmeng M75)
  services.logind.settings = {
    Login = {
      HandlePowerKey = "ignore";
      HandlePowerKeyLongPress = "ignore";
    };
  };

  systemd.settings.Manager.DefaultTimeoutStopSec = "15s";
  # Same for the user manager (user services are what usually hang at logout/shutdown).
  systemd.user.settings.Manager.DefaultTimeoutStopSec = "15s";
}
