{ config, pkgs, inputs, ... }:

{

  imports = [ ../users/simon/nixos.nix ];

  nix = {
    extraOptions = ''
      experimental-features = nix-command flakes
    '';
   };

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  # Windows ligger på egen disk (nvme0n1) med egen ESP. systemd-boot
  # chainloader til Bootmgfw.efi via EDK2-shellet på handlen HD0b.
  boot.loader.systemd-boot.windows."11".efiDeviceHandle = "HD0b";
  boot.loader.efi.canTouchEfiVariables = true;

  boot.supportedFilesystems = [ "ntfs" ];

  networking.hostName = "exit";

  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Oslo";
  time.hardwareClockInLocalTime = true;

  i18n.defaultLocale = "en_US.UTF-8";

  # Enable the X11 windowing system (still needed for some X11 apps under Wayland).
  services.xserver.enable = true;

  # Enable the KDE Plasma 6 Desktop Environment with SDDM.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "no";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "no";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.permittedInsecurePackages = ["openssl-1.1.1w" "electron-25.9.0"];

  environment.systemPackages = with pkgs; [
    _1password-gui
    claude-code
    discord
    distrobox
    efibootmgr
    ethtool
    firefox
    git
    google-chrome
    neovim
    nextcloud-client
    nodejs
    slack
    spotify
    sublime-merge
    vim
    zed-editor
    wget
    # KDE extras
    kdePackages.kate
    kdePackages.kcalc
    kdePackages.filelight
    kdePackages.partitionmanager
  ] ++ [
    inputs.ghostty.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # Drop default Plasma apps you don't want.
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa        # music player
    konsole      # terminal — replace with your preferred one if needed
    khelpcenter
  ];

  # Fonts
  fonts.fontDir.enable = true;
  fonts.packages = with pkgs; [
    recursive
    nerd-fonts.fira-code
  ];

  programs.zsh.enable = true;

  # Lar prebuildede, dynamisk linkede Linux-binærer kjøre (f.eks. pnpm 12's
  # Rust-binær). Setter opp /lib/ld-linux-x86-64.so.2 mot en glibc i nix-store.
  programs.nix-ld.enable = true;

  virtualisation.docker.enable = true;

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Rex kjører som en user systemd-tjeneste. Uten lingering starter ikke
  # user-enheter før harald logger inn interaktivt, så rex ville ikke være
  # oppe etter kaldstart der ingen logger på KDE.
  users.users.harald.linger = true;

  # --- Fjerntilgang: maskinen skal kunne vekkes og nås uten noen ved tastaturet ---

  # Aldri dvale. Plasma regner ikke SSH-økter som aktivitet, og la maskinen i
  # dvale midt i jobber. Slås den av, vekkes den med Wake-on-LAN.
  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  # Wake-on-LAN med magic packet på alle kablede kort (64 = magic).
  networking.networkmanager.settings.connection."ethernet.wake-on-lan" = 64;

  # SSH i initrd (port 2222), så diskpassordet kan skrives inn utenfra etter en
  # kaldstart. Vertsnøkkelen ligger utenfor nix store og må finnes før bytte:
  #   sudo ssh-keygen -t ed25519 -N "" -f /etc/secrets/initrd/ssh_host_ed25519_key
  boot.initrd.availableKernelModules = [ "atlantic" "igc" ];
  boot.initrd.network.enable = true;
  boot.initrd.network.flushBeforeStage2 = true;
  boot.initrd.network.ssh = {
    enable = true;
    port = 2222;
    hostKeys = [ "/etc/secrets/initrd/ssh_host_ed25519_key" ];
    authorizedKeys = config.users.users.harald.openssh.authorizedKeys.keys;
  };
  boot.initrd.systemd.network.enable = true;
  boot.initrd.systemd.network.networks."10-lan" = {
    matchConfig.Type = "ether";
    networkConfig.DHCP = "yes";
  };
  # Innlogging i initrd går rett til passordspørsmålet for disken.
  boot.initrd.systemd.users.root.shell = "/bin/systemd-tty-ask-password-agent";

  # Tilgang utenfra hjemmenettet.
  services.tailscale.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  system.stateVersion = "26.05";

}
