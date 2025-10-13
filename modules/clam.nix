{ config, pkgs, ... }: {
  services.clamav = {
    daemon.enable = true;
    updater.enable = true;
    daemon.settings = {
      OnAccessPrevention = true;
      OnAccessExtraScanning = true;
      OnAccessMountPath = [
        ""
        ""
      ];
      OnAccessExcludeUname = "clamav";
      VirusEvent = "mv %f /home/userName/quarantine";
      User = "clamav";
    };
  };
}
