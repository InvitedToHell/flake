{ ... }:

{
  imports = [
    ./beszel/beszel.nix
    ./degoog/degoog.nix
    ./fail2ban/fail2ban.nix
    ./forgejo/forgejo.nix
    ./immich/immich.nix
#    ./koito/koito.nix
    ./multi-scrobbler/multi-scrobbler.nix
    ./matrix/matrix.nix
    ./matrix/matrixrtc.nix
#    ./matrix/bridges/whatsapp.nix
#    ./matrix/bridges/signal.nix
#    ./matrix/bridges/discord.nix
    ./navidrome/navidrome.nix
    ./pocket-id/pocket-id.nix
    ./tiny-auth/tiny-auth.nix
    ./gameserver/minecraft.nix
    ./gameserver/minecraft-2.nix
  ];
}
