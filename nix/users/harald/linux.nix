{ config, pkgs, lib, currentSystemName ? null, ... }:

{
  programs.rex.enable = currentSystemName == "exit-kde";
  services.rex.enable = currentSystemName == "exit-kde";
  # Rex kjører egen tailscale-node så klienter kobler direkte til rex
  # (uten SSH-hopp). Navnet rexit skiller den fra maskinens egen
  # tailscale-node, som heter exit.
  services.rex.tailscale = {
    enable = currentSystemName == "exit-kde";
    hostname = "rexit";
  };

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

  # KDEs kded5-gtkconfig skriver en fullstendig .gtkrc-2.0 (cursor, ikoner,
  # font, osv.) — home-manager-gtk-modulen skriver bare theme. Vi lar KDE
  # eie fila; ellers overskriver KDE home-managers symlink, og neste switch
  # feiler på backup-kollisjon. GTK3/4 forblir styrt av home-manager.
  home.file.".gtkrc-2.0".enable = lib.mkForce false;

  # Misc configuration files --------------------------------------------------------------------
  xdg.configFile."terminator/config".text = builtins.readFile ./terminator;
}
