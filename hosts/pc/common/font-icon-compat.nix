# copy the files to ram on boot to reduce load times
# gosh darn it bindfs you're slooowww
{pkgs, ...}: let
  # Mount options for the ram mounts
  mountOptions = [
    "noexec"
    "noatime"
    "mode=755"
    "x-gvfs-hide"
    "huge=within_size"
  ];
in {
  # For compatibility with flatpak etc.
  fonts.fontDir.enable = true;

  # Fonts
  fileSystems."/usr/share/fonts" = {
    device = "none";
    fsType = "tmpfs";
    options = mountOptions ++ [
      "size=1G"
    ];
  };

  # Icons
  fileSystems."/usr/share/icons" = {
    device = "none";
    fsType = "tmpfs";
    options = mountOptions ++ [
      "size=1G"
    ];
  };

  # Themes
  fileSystems."/usr/share/themes" = {
    device = "none";
    fsType = "tmpfs";
    options = mountOptions ++ [
      "size=512M"
    ];
  };

  systemd.services."font-icon-ramdisk" = {
    enable = true;
    description = "Mount fonts/icons/themes to ramdisk for compatibility";
    wantedBy = [
      "sysinit.target"
    ];
    after = [
      "local-fs.target"
    ];
    serviceConfig.Type = "oneshot";
    script = ''
      # allow modification
      ${pkgs.mount}/bin/mount /usr/share/fonts -o remount,rw -t tmpfs
      ${pkgs.mount}/bin/mount /usr/share/icons -o remount,rw -t tmpfs
      ${pkgs.mount}/bin/mount /usr/share/themes -o remount,rw -t tmpfs
      
      # copy all files, skip existing (for updates)
      cp -rnL /run/current-system/sw/share/X11/fonts/. /usr/share/fonts
      cp -rnL /run/current-system/sw/share/icons/. /usr/share/icons
      cp -rnL /run/current-system/sw/share/themes/. /usr/share/themes
      
      # remount as read only
      ${pkgs.mount}/bin/mount /usr/share/fonts -o remount,ro -t tmpfs
      ${pkgs.mount}/bin/mount /usr/share/icons -o remount,ro -t tmpfs
      ${pkgs.mount}/bin/mount /usr/share/themes -o remount,ro -t tmpfs
    '';
  };
}
