{
  inputs,
  ...
}: {
  imports = [
    inputs.bootvine.nixosModules.default
  ];

  services.bootvine = {
    enable = true;
  };
  services.kmscon = {
    enable = true;
    useXkbConfig = true;
    config = {
      hwaccel = true;
      libseat = true;
      font-name = "0xProto Nerd Font";
    };
  };

  boot.initrd.kernelModules = [ "nvidia" ];
  console = {
    earlySetup = true;
  };

  services.getty.enable = false;
  boot.consoleLogLevel = 3;
}
