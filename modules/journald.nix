{ config, pkgs, ... }: {
  services.journald.extraConfig = ''
    Storage=persistent
    Compress=yes
    ForwardToSyslog=no
    MaxRetentionSec=1month
    SystemMaxUse=1G;
  '';
}
