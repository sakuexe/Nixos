{
  config,
  pkgs,
  lib,
  ...
}:
{
  options.hyprland = {
    enable = lib.mkEnableOption "Enables Hyprland configuration";
  };

  config = lib.mkIf config.hyprland.enable {
    # hyprland ricing dependencies
    # the bar, wallpaper, notifications, clipboard, power menu and screenshots
    # come from noctalia (modules/hyprland.nix)
    home.packages = with pkgs; [
      nautilus
      gsettings-qt

      # system controls
      playerctl # cli audio controls
      pavucontrol

      # images
      eog
    ];

    # ~/.local/share/noctalia/plugins is noctalia's built-in local plugin source.
    # the whole folder is linked, so new plugins in dotfiles show up without a rebuild
    xdg.dataFile."noctalia/plugins".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Nixos/dotfiles/noctalia/plugins";

    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      # x11.enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 16;
    };

    gtk = {
      enable = true;
      colorScheme = "dark";

      theme = {
        name = "Adwaita-dark";
        package = pkgs.gnome-themes-extra;
      };

      gtk4.theme = null;

      iconTheme = {
        name = "Adwaita";
        package = pkgs.adwaita-icon-theme;
      };
    };

    qt = {
      enable = true;
      platformTheme.name = "adwaita";
      style = {
        name = "Adwaita-dark";
        package = pkgs.gnome-themes-extra;
      };
    };
  };
}
