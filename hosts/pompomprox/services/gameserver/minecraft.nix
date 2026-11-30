{
  config,
  pkgs,
  inputs,
  ...
}:

{
  services.minecraft-servers = {
    enable = true;
    eula = true;

    servers.fabric = 	{
      enable = true;
      package = pkgs.fabricServers.fabric-26_3.override {
        loaderVersion = "0.20.1";
        jre_headless = pkgs.jdk25; 
      };
      jvmOpts = [
        "-Xms4G"
        "-Xmx9G"
        "-XX:+UseG1GC"
      ];

      serverProperties = {
        motd = "PompomServer:tm:";
        difficulty = "normal";
        online-mode = true;
        white-list = true;
        spawn-protection = 0;
      };

      whitelist = {
        InvitedToHell = "924e545e-73df-407d-9949-5b86edb13f05";
        InvitedToHeaven = "935f9293-6072-4a55-9379-247a16c3792c";
        RumpelKuh = "43ebbdfd-f3b7-4fae-ae73-e9abb46afa8f";
      };

      operators = {
        InvitedToHell = "924e545e-73df-407d-9949-5b86edb13f05";
        InvitedToHeaven = "935f9293-6072-4a55-9379-247a16c3792c";
      };

      #symlinks."mods" = "/var/lib/minecraft/mods";
    };
  };

  networking.firewall.allowedTCPPorts = [ 25565 ];
}
