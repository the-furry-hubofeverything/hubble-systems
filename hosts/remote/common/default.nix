{lib, ...}: {
  imports = [
    ../../common/servers
    ../../common/nix-settings.nix
    ../../common/hubbleGroups.nix
    ../../common/security.nix
    ../../common/development.nix
    ../../common/bash-config.nix
    ../../common/network-tuning.nix

    ../../common/services/nebula.nix
    ../../common/services/monitoring.nix

    ../../common/services/nix-builder.nix
  ];

  # Set your time zone.
  time.timeZone = "America/Phoenix";

  boot.loader.systemd-boot.configurationLimit = 3;

  # Since we can't manually respond to a panic, just reboot.
  boot.kernelParams = ["panic=1" "boot.panic_on_fail"];

  # Don't allow emergency mode, because we don't have a console.
  systemd.enableEmergencyMode = false;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_CA.UTF-8";

  # Distribute irq over multiple cores
  services.irqbalance.enable = true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
