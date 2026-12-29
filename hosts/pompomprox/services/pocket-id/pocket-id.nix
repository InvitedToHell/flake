{ config, inputs, pkgs, ... }:

let
  pkgs-unstable = inputs.unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  services.pocket-id = {
    enable = true;
    package = pkgs-unstable.pocket-id;

    credentials = {
      ENCRYPTION_KEY = "/etc/secret/pocket-id/encryption-key";
    };

    settings = {
      # <https://pocket-id.org/docs/configuration/environment-variables>
      APP_URL = "https://id.${config.domain}";
      TRUST_PROXY = true;
      HOST = "127.0.0.1";
      PORT = 9000;
    };
  };
  services.caddy.virtualHosts."id.${config.domain}".extraConfig = ''
    reverse_proxy http://127.0.0.1:9000
  '';
}
