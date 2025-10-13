{ config, pkgs, ... }: {
  # virt reduce redundant writes
  #fileSystems."/nix/store".options = [ "noatime" ];

  virtualisation = {
    docker.rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };
}
