{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.hyprland = {
    enable = lib.mkEnableOption "enables hyprland and the hyprland specific programs";
    # the config lives in dotfiles/noctalia (linked by homemodules/dotfiles.nix)
    noctalia.enable = lib.mkEnableOption "noctalia shell (bar, launcher, notifications, wallpaper)";
  };

  config = lib.mkIf config.hyprland.enable {
    # nixpkgs module (programs/wayland/noctalia.nix), the package comes from cache.nixos.org
    # for a newer release than the stable channel has: package = pkgs.unstable.noctalia;
    programs.noctalia = lib.mkIf config.hyprland.noctalia.enable {
      enable = true;
      # started by graphical-session.target, which uwsm brings up
      systemd.enable = true;
      # networkmanager, bluetooth, upower and power-profiles-daemon for the widgets
      recommendedServices.enable = true;
    };

    # enable hyprland
    programs.hyprland.enable = true;
    programs.hyprland.withUWSM = true;

    services.displayManager.defaultSession = lib.mkForce "hyprland-uwsm";

    # hint electron apps to use Wayland
    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    # enable screensharing
    # (programs.hyprland already adds xdg-desktop-portal-hyprland)
    xdg.portal = {
      extraPortals = with pkgs; [
        xdg-desktop-portal-gtk
        xdg-desktop-portal-gnome
      ];
      config.common = {
        default = [
          "hyprland"
          "gtk"
        ];
        # Important for dark mode / prefers-color-scheme
        "org.freedesktop.impl.portal.Settings" = [ "gtk" ];
      };
    };

    xdg.mime.defaultApplications = {
      "application/pdf" = "firefox.desktop";
      "image/svg+xml" = "firefox.desktop";
      "image/png" = "org.gnome.eog.desktop";
      "image/jpeg" = "org.gnome.eog.desktop";
      "image/gif" = "org.gnome.eog.desktop";
      # "video/mp4" = "vlc.desktop";
      # "video/mp3" = "vlc.desktop";
      # "video/webm" = "vlc.desktop";
    };

    # gvfs provides the udisks2 volume monitor nautilus needs to list/mount drives
    # (normally enabled by the gnome desktop module, which isn't used here)
    services.gvfs.enable = true;
  };
}
