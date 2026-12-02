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
in
{
  imports = [
    "${inputs.unstable}/nixos/modules/services/web-apps/koito.nix"
  ];

  services.koito = {
    enable = true;
    package = unstable.koito;
    openFirewall = false;

    environment = {
      KOITO_BIND_ADDR = "[::1]";
      KOITO_LISTEN_PORT = 7300;
      KOITO_CONFIG_DIR = "/var/lib/koito";
      KOITO_DEFAULT_THEME = "black";
      KOITO_LOGIN_GATE = "false";
    };
  };

  services.caddy.virtualHosts."fm.${config.matrixDomain}".extraConfig = ''
    reverse_proxy [::1]:7300
  '';
}
