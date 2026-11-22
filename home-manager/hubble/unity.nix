# Modfied original nix file by Laggron ala https://gist.github.com/nil-vr/09f6ebf470701d007553cf0de7c2c3ee?permalink_comment_id=6196632#gistcomment-6196632
{
  lib,
  pkgs,
  ...
}: let
  # corefonts/dejavu/liberation are already bundled in the fhsEnv on nixpkgs unstable
  # needs unzip for unity module installs
  unityhub = pkgs.unityhub.override {extraPkgs = p: [p.ipafont p.unzip];};

in {
  home.packages = [
    unityhub
    (pkgs.alcom.overrideAttrs (oldAttrs: {
      patches =
        oldAttrs.patches or []
        ++ [
          (pkgs.replaceVars ./unity-fhsenv.diff {
            fhsEnvPath = lib.getExe unityhub.fhsEnv;
          })
        ];
    }))
  ];

}
