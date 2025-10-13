{ config, pkgs, ... }: {
 programs.librewolf = {
    enable = true;

    extensions = [
      "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi"
      "https://addons.mozilla.org/firefox/downloads/latest/darkreader/latest.xpi"
    ];

    profiles.default = {
      bookmarks = [
        {
          name = "YouTube";
          url = "https://youtube.com";
        }
        {
          name = "Nix Packages Search";
          url = "https://search.nixos.org/packages";
        }
        {
          name = "MyNixOS";
          url = "https://mynixos.com";
        }
      ];
    };
  };
}
