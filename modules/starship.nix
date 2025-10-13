{ config, pkgs, ... }: {
  home-manager.users.userName = { pkgs, ... }: {
    programs.starship = {
      enable = true;

      settings = {
        character = {
          success_symbol = "[❯❯](bold 208)";
          error_symbol = "[ ❯❯](bold red)";
          vimcmd_symbol = "[❮❮](bold 208)";
        };

        jobs = {
          symbol = "[](bold white)";
          number_threshold = 1;
        };

        cmd_duration = {
          format = "took [$duration](bold 208)";
        };

        aws = {
          symbol = "[󰤉](bold yellow)";
        };
      };
    };
  };
}
