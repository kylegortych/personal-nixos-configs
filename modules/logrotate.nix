{ config, pkgs, ... }: {
  services.logrotate = {
    enable = true;
    settings = {
      suricata = {
        files = [
          "/var/log/suricata/*.log"
          "/var/log/suricata/*.json"
        ];
        rotate = 3; 
        frequency = "hourly";
        missingok = true;
        notifempty = true;
        compress = true;
        delaycompress = true;  
        create = true;
        postrotate = ''
          # Reload Suricata using systemctl to handle log rotation properly
          systemctl reload suricata.service || true
        '';
      };
    };
  };
}
