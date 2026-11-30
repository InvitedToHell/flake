{
  config,
  pkgs,
  inputs,
  ...
}:

{
  services.minecraft-servers.servers.fabric-2 = {
    enable = true;
    package = pkgs.fabricServers.fabric-26_3.override {
      loaderVersion = "0.20.1";
      jre_headless = pkgs.jdk25;
    };
    jvmOpts = [
      "-Xms2G"
      "-Xmx6G"
      "-XX:+UseG1GC"
    ];

    serverProperties = {
      motd = "PompomServer:tm: #2";
      difficulty = "normal";
      online-mode = true;
      white-list = true;
      spawn-protection = 0;
      server-port = 25566;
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
  };

  networking.firewall.allowedTCPPorts = [ 25566 ];
}
