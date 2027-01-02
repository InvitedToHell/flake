{
  config,
  inputs,
  lib,
  ...
}:

let
  # Site administration -> Actions -> Runners -> Create new runner
  # Put the UUID here and the token into /etc/secret/forgejo/runner-token.
  # The runner stays off as long as this is null.
  uuid = "a4400a46-4b81-4d06-ab73-bfe9315d3b4a";
in
{
  # Not in 26.05 yet
  imports = [
    "${inputs.unstable}/nixos/modules/services/continuous-integration/forgejo-runner.nix"
  ];

  services.forgejo-runner.instances = lib.mkIf (uuid != null) {
    pompomprox = {
      enable = true;

      settings = {
        server.connections.pompomgit = {
          url = config.services.forgejo.settings.server.ROOT_URL;
          inherit uuid;
          token = null;
        };

        runner = {
          capacity = 2;
          labels = [
            "ubuntu-latest:docker://node:24-bookworm"
            "debian-latest:docker://node:24-bookworm"
            "alpine-latest:docker://node:24-alpine"
          ];
        };
      };

      secrets.server.connections.pompomgit.token_url = "/etc/secret/forgejo/runner-token";
    };
  };

  # Job containers get their own podman networks and resolve names
  # through aardvark-dns on the host side of the bridge.
  networking.firewall.interfaces."podman+".allowedUDPPorts = [ 53 ];
}
