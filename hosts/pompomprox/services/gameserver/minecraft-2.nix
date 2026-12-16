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
      sharkm4n = "ed6ebee1-e0e3-4d63-9447-210cec7a8645";
      EasyFriSi = "7db92dae-134e-4aa2-b592-ad67bfeea2de";
      Sepkek = "5c0c505a-03e7-4792-8289-efa8565fdbd3";
      Perfect_Blue = "d1eb8cd4-01b9-4680-8552-d8a8176c016c";
      mquechen = "9b6a73d1-0e0e-4329-b7c7-d2f1a64b2eff";
      Secret_Dare = "82066ad6-f966-4361-aedd-f2a9a6582011";
      Sinuskurrv = "f24c8ab5-c306-4a4b-9221-fb48ba9c4139";
      Maskulinus420 = "a3f5509e-730d-483f-a006-0b5e1fbb480b";
      Nachtrapp = "bf18a024-be04-46aa-a488-6241c15c584f";
      Sophie27268 = "306b1ebb-358e-42bb-8e9e-7666f339a063";
      Katerium = "c37f2071-1f6a-41ce-aa31-2d81d4d408ed";
      joel161 = "f7d091e7-9b98-4f68-82c6-5724ad34b6f0";
};

    operators = {
      InvitedToHell = "924e545e-73df-407d-9949-5b86edb13f05";
      InvitedToHeaven = "935f9293-6072-4a55-9379-247a16c3792c";
      RumpelKuh = "43ebbdfd-f3b7-4fae-ae73-e9abb46afa8f";
    };
  };

  networking.firewall.allowedTCPPorts = [ 25566 ];
}
