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
      endoffline = "e8df6272-e73f-4dfa-a630-5e6260fbe9db";    
      Zen18 = "2832221f-70b8-4cbb-b0b1-6a9053dd22e8";
      GoJulian = "c5f3b8b1-c6f7-4aac-8e0a-e4e02c1ca47d";
      "2phillis" = "74c9a261-c6a9-4486-a0d5-b168bf8c7379";
      ennxxea = "886ef574-96be-4c10-842d-095fbd87cc45";
      mosaik67 = "dba83643-de16-4640-a506-deb5dd00e141";
};

    operators = {
      InvitedToHell = "924e545e-73df-407d-9949-5b86edb13f05";
      InvitedToHeaven = "935f9293-6072-4a55-9379-247a16c3792c";
      RumpelKuh = "43ebbdfd-f3b7-4fae-ae73-e9abb46afa8f";
    };
  };

  networking.firewall.allowedTCPPorts = [ 25566 ];
}
