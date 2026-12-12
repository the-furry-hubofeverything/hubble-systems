# PC common configs
{
  inputs,
  lib,
  outputs,
  ...
}: let
  # Mount options for the bind mounts
  mountOptions = [
    "ro"
    "x-gvfs-hide"
    # Resolves symlinks as if they were real files
    # Needed for things like OnlyOffice
    "resolve-symlinks"
  ];
in {
  imports = [
    inputs.hardware.nixosModules.common-pc

    inputs.lanzaboote.nixosModules.lanzaboote
    inputs.nixpkgs-xr.nixosModules.nixpkgs-xr

    ./pc.nix
    ./gaming.nix
    ./performance-tweaks.nix
    ./security.nix
    ./wayland.nix
    ./audio.nix
    ./boot-screen.nix

    # ./desktop-environments/gnome.nix
    ./desktop-environments/niri.nix

    ./hardware/logitechWheelSupport.nix
    ./hardware/VR.nix

    ./programs/kdeconnect.nix
    ./programs/lanzaboote.nix
    ./programs/libvirt.nix
    # ./programs/libvirt-win10vm.nix
    ./programs/nix-alien.nix

    ../../common/security.nix
    ../../common/nix-settings.nix
    ../../common/development.nix
    ../../common/hubbleGroups.nix
    ../../common/bash-config.nix
    ../../common/network-tuning.nix

    ../../common/dhcp-ntp.nix

    # outputs.nixosModules.flamenco
    # ../../common/services/flamenco.nix

    ../../common/services/nebula.nix
    ../../common/services/monitoring.nix

    # ../../common/filesystems/zfs.nix
  ];

  boot.loader.systemd-boot.configurationLimit = 3;

  # Set your time zone.
  time.timeZone = "America/Vancouver";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_CA.UTF-8";
  i18n.supportedLocales = [
    #    "en_CA.UTF-8/UTF-8"
    #    "zh_CN.UTF-8/UTF-8"
    "all"
  ];

  # networking.networkmanager.wifi.backend = "iwd";
  networking.networkmanager.wifi.powersave = false;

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
    buildMachines = [
      {
        hostName = "nixremote@enterprise.nebula.gulo.dev";
        system = "x86_64-linux";
        protocol = "ssh-ng";
        # default is 1 but may keep the builder idle in between builds
        maxJobs = 8;
        # how fast is the builder compared to your local machine
        speedFactor = 1;
        supportedFeatures = ["nixos-test" "benchmark" "big-parallel" "kvm"];
        mandatoryFeatures = [];
      }
      {
        hostName = "nixremote@titan.nebula.gulo.dev";
        system = "x86_64-linux";
        protocol = "ssh-ng";
        # default is 1 but may keep the builder idle in between builds
        maxJobs = 8;
        speedFactor = 1;
        supportedFeatures = ["nixos-test" "benchmark" "big-parallel" "kvm"];
        mandatoryFeatures = [];
      }
      {
        hostName = "nixremote@lily.nebula.gulo.dev";
        system = "x86_64-linux";
        protocol = "ssh-ng";
        maxJobs = 2;
        speedFactor = 1;
        supportedFeatures = ["nixos-test" "benchmark" "big-parallel" "kvm"];
        mandatoryFeatures = [];
      }
      {
        hostName = "nixremote@alex.nebula.gulo.dev";
        system = "aarch64-linux";
        protocol = "ssh-ng";
        maxJobs = 8;
        speedFactor = 2;
        supportedFeatures = ["nixos-test" "benchmark" "big-parallel" "kvm"];
        mandatoryFeatures = [];
      }
    ];
    distributedBuilds = true;
  };

  # For rquickshare in home-manager
  networking.firewall.allowedTCPPorts = [30609];

  programs.ssh.extraConfig = ''
    Match Host *.nebula.gulo.dev User nixremote
      IdentityFile /home/hubble/.ssh/id_nixremote
  '';

  # Fonts
  fileSystems."/usr/share/fonts" = {
    device = "/run/current-system/sw/share/X11/fonts";
    fsType = "fuse.bindfs";
    options = mountOptions;
  };

  # Icons
  fileSystems."/usr/share/icons" = {
    device = "/run/current-system/sw/share/icons";
    fsType = "fuse.bindfs";
    options = mountOptions;
  };

  # Themes
  fileSystems."/usr/share/themes" = {
    device = "/run/current-system/sw/share/themes";
    fsType = "fuse.bindfs";
    options = mountOptions;
  };

  system.stateVersion = "23.05";
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
