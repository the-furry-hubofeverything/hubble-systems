{
  lib,
  stdenvNoCC,
  fetchurl,
  p7zip,
  player,
  ...
}: let
  build = player:
    stdenvNoCC.mkDerivation {
      name = "wii-pointer";
      version = "2024-04-02";

      src = fetchurl {
        name = "linux-cursors.7z";
        url = "https://web.archive.org/web/20261205034355/https://files.primm.gay/extras/cursors/Wii/Linux%20Cursors%20Scalabler.7z";
        hash = "sha256-3ptLkwi8E4oh9m0WSRkdMvkOySZ6yuuKMtJO4WcXv9Y=";
      };

      unpackPhase = ''
        ${p7zip}/bin/7z x $src
      '';

      installPhase = ''
        install -dm 755 $out/share/icons
        cp -dr --no-preserve='ownership' 'Wii-Pointer-P${toString player}' $out/share/icons/
      '';

      meta = {
        description = "Wii pointer cursor theme (Player ${toString player})";
        homepage = "https://primm.gay/extras/other/cursors/";
        # From README.txt - Feel free to use these wherever you want, as long as it's for non-commercial use.
        # And finally, credit of any form would also be greatly appreciated if you use these in a public distribution!
        license = lib.licenses.unfree;
        platforms = lib.platforms.all;
        maintainers = with lib.maintainers; [hubble];
      };
    };
in
  build player
