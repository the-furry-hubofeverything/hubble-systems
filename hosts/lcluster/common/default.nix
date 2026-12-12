{
  inputs,
  outputs,
  lib,
  ...
}: let
  nixos-hardware = inputs.hardware.nixosModules;
in {
  imports = [
    nixos-hardware.common-pc
    nixos-hardware.common-pc-ssd
    nixos-hardware.common-pc-laptop

    inputs.impermanence.nixosModules.impermanence

    # ACME+nginx reverse proxy
    ../../common/services/acme-nginx-rp.nix


    # k3s
    # ./services/k3s.nix

    # sheepit-client
    # ./services/sheepit.nix

    # flamenco
    # outputs.nixosModules.flamenco
    # ../../common/services/flamenco.nix

    # nebula
    ../../common/services/nebula.nix

    ../../common/services/monitoring.nix

    ../../common/services/nix-builder.nix

    ../../common/servers
    ../../common/servers/avahi.nix

    ../../common/impermanence.nix
    ../../common/nix-settings.nix
    ../../common/hubbleGroups.nix
    ../../common/development.nix
    ../../common/security.nix
    ../../common/bash-config.nix
    ../../common/network-tuning.nix

    ../../common/dhcp-ntp.nix

    ../../common/filesystems/btrfs-with-rollback.nix
    ../../common/filesystems/mergerfs.nix
    ../../common/filesystems/zfs.nix
  ];
  # TODO implement auto update to github flake, add action to update flake.lock
  # system.autoUpgrade.enable = true;
  # Set your time zone.
  time.timeZone = "America/Vancouver";

  boot.loader.systemd-boot.configurationLimit = 3;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_CA.UTF-8";

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  nix = {
    settings = {
      substituters = [
        "https://cache.nixos-cuda.org"
      ];
      trusted-public-keys = [
        "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      ];
    };
  };
  # === PERFORMANCE TWEAKS ===

  # CPU thermal
  services.thermald.enable = true;

  # Distribute irq over multiple cores
  services.irqbalance.enable = true;

  # OpenGL for hardware accelerated tasks
  hardware.graphics = {
    enable = true;
    # Vulkan support
    enable32Bit = true;
  };

  powerManagement.cpuFreqGovernor = "performance";

  # === OTHER TWEAKS ===
  # As they are going to be sitting on a shelf (not to mention without internal HDDs),
  # Active drive protection is not necessary
  services.hdapsd.enable = false;

  boot.kernelModules = [
    # Filesystems I'd likely to be working with
    "ntfs3"
    "ext4"
    "btrfs"
    "zfs"
    # "bcachefs"
  ];

  # Manually override swraid to be disabled, since I'm not using it and it's enabled by default with stateVersion < 23.11
  boot.swraid.enable = false;

  # Disallow any SSH connections except from nebula or local subnet
  services.openssh.extraConfig = lib.mkOrder 100 ''
    Match Address !192.168.88.0/24,!10.86.87.0/24,!10.86.127.0/24
      AllowUsers !*
  '';

  # Allow local admin access after failed boot
  systemd.enableEmergencyMode = true;
  boot.initrd.systemd.emergencyAccess = true;

  system.stateVersion = lib.mkDefault "23.05";
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
