{ config, pkgs, ... }: {
  fonts.packages = with pkgs; [
    (nerd-fonts.code-new-roman)
    corefonts
    vistafonts
    google-fonts
  ];
}
