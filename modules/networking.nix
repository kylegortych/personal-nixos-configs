{ config, pkgs, ... }: {
  #disable offloads for IDPS
  networking = {
    wireless.enable = false;  # Enables wireless support via wpa_supplicant.

    # Configure network proxy if necessary
    # networking.proxy.default = "http://user:password@proxy:port/";
    # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

    # Enable networking
    networkmanager.enable = true;
    networkmanager.dns = "blank";

    # Open ports in the firewall.
    # firewall.allowedTCPPorts = [ ... ];
    # firewall.allowedUDPPorts = [ ... ];
    # Or disable the firewall altogether.
    # firewall.enable = false;
    hostName = "Blank";
    interfaces.thing = {
      useDHCP = true;
      mtu = 1;
    };
  };

  # DNS hardening

  # Use systemd service to set ethtool options
}
