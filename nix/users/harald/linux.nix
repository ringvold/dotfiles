{ config, pkgs, lib, currentSystemName ? null, ... }:

{
  programs.rex.enable = currentSystemName == "exit-kde";
  services.rex.enable = currentSystemName == "exit-kde";

  dconf.settings = {
    "org/gnome/mutter" = {
      overlay-key = "Super_R";
    };
    "org/gnome/desktop/input-sources" = {
      xkb-options = [ "terminate:ctrl_alt_bksp" "lv3:caps_switch"];
    };
  };

  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
    };

    gtk3.extraConfig = { gtk-application-prefer-dark-theme = 0; };
    gtk4.extraConfig = { gtk-application-prefer-dark-theme = 0; };
    gtk4.theme.name = "Adwaita-dark";
  };

  # Misc configuration files --------------------------------------------------------------------
  xdg.configFile."terminator/config".text = builtins.readFile ./terminator;
}
