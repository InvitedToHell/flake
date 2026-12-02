{
  config,
  pkgs,
  inputs,
  ...
}:

let
  unstable = import inputs.unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };

  baseUrl = "https://fm.${config.matrixDomain}/ms";

  configJson = builtins.toJSON {
    port = 9078;
    baseUrl = baseUrl;

    sources = [
      {
        id = "cider";
        name = "Cider";
        type = "endpointlfm";
        configureAs = "source";
        enable = true;
        data = {
          apiKey = "cider";
          slug = "cider";
          username = "cider";
        };
      }
    ];

    clients = [
      {
        id = "koito";
        name = "Koito";
        type = "koito";
        configureAs = "client";
        enable = true;
        data = {
          url = "https://fm.${config.matrixDomain}";
          token = "[[MS_KOITO_TOKEN]]";
          username = "[[MS_KOITO_USER]]";
        };
      }
    ];
  };
in
{
  environment.etc."multi-scrobbler/config.json".text = configJson;

  systemd.services.multi-scrobbler = {
    description = "Multi-Scrobbler";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];

    environment = {
      CONFIG_DIR = "/etc/multi-scrobbler";
      DATA_DIR = "/var/lib/multi-scrobbler";
      LOGS_DIR = "/var/log/multi-scrobbler";
      PORT = "9078";
      BASE_URL = baseUrl;
      TRUST_PROXY = "true";
      ALLOWED_HOSTS = "fm.${config.matrixDomain}";
    };

    serviceConfig = {
      ExecStart = "${unstable.multi-scrobbler}/bin/multi-scrobbler";
      EnvironmentFile = "/etc/secret/multi-scrobbler/env";
      DynamicUser = true;
      StateDirectory = "multi-scrobbler";
      StateDirectoryMode = "0700";
      LogsDirectory = "multi-scrobbler";
      LogsDirectoryMode = "0700";
      WorkingDirectory = "/var/lib/multi-scrobbler";
      Restart = "on-failure";
      RestartSec = 10;

      NoNewPrivileges = true;
      PrivateTmp = true;
      ProtectHome = true;
      ProtectSystem = "strict";
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
      RestrictSUIDSGID = true;
    };
  };

  systemd.services.multi-scrobbler-maloja-shim = {
    description = "Multi-Scrobbler Maloja API shim for Cider";
    wantedBy = [ "multi-user.target" ];
    after = [ "multi-scrobbler.service" ];

    environment.PYTHONDONTWRITEBYTECODE = "1";

    serviceConfig = {
      ExecStart = "${pkgs.python3}/bin/python3 ${./maloja-shim.py}";
      EnvironmentFile = "/etc/secret/multi-scrobbler/env";
      DynamicUser = true;
      Restart = "on-failure";
      RestartSec = 5;

      NoNewPrivileges = true;
      PrivateTmp = true;
      ProtectHome = true;
      ProtectSystem = "strict";
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
      RestrictSUIDSGID = true;
      RestrictAddressFamilies = [
        "AF_INET"
        "AF_INET6"
      ];
    };
  };

  services.caddy.virtualHosts."fm.${config.matrixDomain}".extraConfig = ''
    @multiScrobblerIngress path /ms/apis/audioscrobbler /ms/apis/audioscrobbler/*
    handle @multiScrobblerIngress {
      reverse_proxy 127.0.0.1:9079
    }

    @multiScrobbler path /ms /ms/*
    handle @multiScrobbler {
      forward_auth 127.0.0.1:3030 {
        uri /api/auth/caddy
        copy_headers Remote-User Remote-Email Remote-Name
      }
      reverse_proxy [::1]:9078
    }
  '';
}
