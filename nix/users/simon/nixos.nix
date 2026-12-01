{ ... }:

{
  # Simon rendrer på maskinen over SSH. Ikke passord (kontoen er låst for
  # passordinnlogging), bare nøkkel. Ikke wheel, altså ingen sudo.
  # docker-gruppa trengs for å kjøre Blender-containeren med GPU, og gir i
  # praksis root på maskinen.
  users.users.simon = {
    isNormalUser = true;
    home = "/home/simon";
    extraGroups = [ "docker" ];
    openssh.authorizedKeys.keys = [
      # Simons offentlige nøkkel limes inn her.
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPmpT3IcW6HuvdLgQh5ZI2lmYC+zmZWB7QokiNFdTNUm simon@maor"
    ];
  };
}
