{ pkgs, ... }:
let
  # Path to your local sddm-astronaut-theme directory
  themePath = /home/userName/Downloads/sddm-astronaut-theme;
  
  # Create a modified theme.conf with your wallpaper and video commented out
  themeConf = pkgs.runCommand "hyprland-kath-conf" {} ''
    # Copy the original config
    cp ${themePath}/Themes/hyprland_kath.conf $out
    
    # Replace background with your custom wallpaper
    sed -i 's|Background=.*|Background="Backgrounds/wallpaper.jpg"|' $out
  '';

  # Create the complete SDDM theme package
  sddmTheme = pkgs.runCommand "sddm-hyprland-kath" {} ''
    # Create theme directory structure
    mkdir -p $out/share/sddm/themes/hyprland_kath
    
    # Copy main QML file
    cp ${themePath}/Main.qml $out/share/sddm/themes/hyprland_kath/
    
    # Copy metadata
    cp ${themePath}/metadata.desktop $out/share/sddm/themes/hyprland_kath/
    
    # Copy our modified theme config
    cp ${themeConf} $out/share/sddm/themes/hyprland_kath/theme.conf
    
    # Copy Components directory
    cp -r ${themePath}/Components $out/share/sddm/themes/hyprland_kath/
    
    # Copy Assets directory (SVG icons)
    cp -r ${themePath}/Assets $out/share/sddm/themes/hyprland_kath/
    
    # Create Backgrounds directory and copy your wallpaper
    mkdir -p $out/share/sddm/themes/hyprland_kath/Backgrounds
    cp /etc/sddm/wallpaper.jpg $out/share/sddm/themes/hyprland_kath/Backgrounds/wallpaper.jpg
    
    # Also copy the video file for when you want to switch (commented out by default)
    cp ${themePath}/Backgrounds/hyprland_kath.mp4 $out/share/sddm/themes/hyprland_kath/Backgrounds/ || true
    
    # Copy required fonts
    mkdir -p $out/share/sddm/themes/hyprland_kath/Fonts
    cp ${themePath}/Fonts/pixelon.regular.ttf $out/share/sddm/themes/hyprland_kath/Fonts/
    
    # Copy OpenSans fonts (commonly used)
    cp -r ${themePath}/Fonts/OpenSans $out/share/sddm/themes/hyprland_kath/Fonts/
    
    # Copy any other fonts the theme might need
    cp ${themePath}/Fonts/ARCADECLASSIC.TTF $out/share/sddm/themes/hyprland_kath/Fonts/ || true
    cp ${themePath}/Fonts/Electroharmonix.otf $out/share/sddm/themes/hyprland_kath/Fonts/ || true
    
    # Set proper permissions
    find $out -type f -exec chmod 644 {} \;
    find $out -type d -exec chmod 755 {} \;
  '';

in {
  # Install the theme package
  environment.systemPackages = [ sddmTheme ];

  # Configure SDDM
  services.displayManager.sddm = {
    enable = true;
    theme = "hyprland_kath";
    wayland.enable = true;
  };

  # Enable Plasma 6
  services.desktopManager.plasma6.enable = true;

  # Ensure SDDM can read your wallpaper and create the directory
  system.activationScripts.sddm-wallpaper = ''
    mkdir -p /etc/sddm
    chmod 755 /etc/sddm
    if [ -f /etc/sddm/wallpaper.jpg ]; then
      chmod 644 /etc/sddm/wallpaper.jpg
    fi
  '';

  # Optional: Set SDDM to use the theme explicitly in case auto-detection fails
  environment.etc."sddm.conf.d/theme.conf".text = ''
    [Theme]
    Current=hyprland_kath
  '';
}
