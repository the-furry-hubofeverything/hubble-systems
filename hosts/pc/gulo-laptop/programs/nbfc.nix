# fan control by directly writing to the EC controller
{pkgs, ...}: let
  myUser = "hubble"; #adjust this to your username
  command = "bin/nbfc_service --config-file '/home/${myUser}/.config/nbfc.json'";
  nbfc-linux = pkgs.nbfc-linux.overrideAttrs (f: p: {
    # add nvidia-ml support
    nativeBuildInputs = p.nativeBuildInputs ++ [
      pkgs.autoAddDriverRunpath
    ];
  });
in {
  environment.systemPackages = [
    nbfc-linux
  ];
  systemd.services.nbfc-service = {
    enable = true;
    description = "NoteBook FanControl service";
    serviceConfig.Type = "simple";
    path = [
      pkgs.kmod
      nbfc-linux
    ];

    script = "${nbfc-linux}/${command}";

    wantedBy = ["multi-user.target"];
  };
}
