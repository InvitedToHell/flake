{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.forgejo;
  domain = "git.${config.domain}";

  port = 3000;
  anubisPort = 3001;
  anubisMetricsPort = 3002;

  voidThemes = [
    "void-iridescent"
    "void-amethyst"
    "void-emerald"
    "void-moonstone"
    "void-ruby"
    "void-sapphire"
    "void-topaz"
  ];

  branding = lib.filter (name: builtins.pathExists (./assets + "/${name}")) [
    "logo.svg"
    "logo.png"
    "favicon.svg"
    "favicon.png"
    "apple-touch-icon.png"
    "home-logo.webp"
  ];

  font = "${pkgs.atkinson-hyperlegible-mono.webfont}/share/fonts/woff2/AtkinsonHyperlegibleMono[wght].woff2";

  renamedTemplates = pkgs.runCommand "forgejo-renamed-templates" { } ''
    mkdir -p $out
    substitute ${cfg.package.data}/templates/user/auth/oauth_container.tmpl $out/oauth_container.tmpl \
      --replace-fail '"sign_in_with_provider" $provider.DisplayName}}' \
        '"sign_in_with_provider" (or (and (eq $provider.DisplayName "Pocket ID") "PompomID") $provider.DisplayName)}}'
    substitute ${cfg.package.data}/templates/user/settings/security/accountlinks.tmpl $out/accountlinks.tmpl \
      --replace-fail '{{$provider.DisplayName}}' \
        '{{or (and (eq $provider.DisplayName "Pocket ID") "PompomID") $provider.DisplayName}}' \
      --replace-fail '{{$loginSource.Name}}' \
        '{{or (and (eq $loginSource.Name "Pocket ID") "PompomID") $loginSource.Name}}'
  '';

  customFiles = {
    "templates/home.tmpl" = ./templates/home.tmpl;
    "templates/custom/signin_mid.tmpl" = ./templates/custom/signin_mid.tmpl;
    "templates/user/auth/oauth_container.tmpl" = "${renamedTemplates}/oauth_container.tmpl";
    "templates/user/settings/security/accountlinks.tmpl" = "${renamedTemplates}/accountlinks.tmpl";
    "public/assets/fonts/atkinson-hyperlegible-mono.woff2" = font;
  }
  // lib.listToAttrs (
    map (
      name: lib.nameValuePair "public/assets/css/theme-${name}.css" (./themes + "/theme-${name}.css")
    ) voidThemes
    ++ map (name: lib.nameValuePair "public/assets/img/${name}" (./assets + "/${name}")) branding
  );
in
{
  imports = [ ./runner.nix ];

  services.forgejo = {
    enable = true;
    package = pkgs.forgejo;
    database.type = "postgres";

    lfs.enable = true;

    dump = {
      enable = true;
      type = "tar.zst";
      age = "7d";
    };

    secrets.mailer = {
      USER = "/etc/secret/forgejo/smtp-user";
      PASSWD = "/etc/secret/forgejo/smtp-password";
    };

    settings = {
      DEFAULT = {
        APP_NAME = "pompomgit";
        APP_SLOGAN = "This is where pompomsoftware is written!";
      };

      server = {
        DOMAIN = domain;
        ROOT_URL = "https://${domain}/";
        HTTP_ADDR = "127.0.0.1";
        HTTP_PORT = port;
        SSH_PORT = 22;
      };

      repository = {
        DEFAULT_PRIVATE = "private";
        DEFAULT_BRANCH = "main";
        ENABLE_PUSH_CREATE_USER = true;
      };

      service = {
        # Accounts are only created through Pocket ID
        DISABLE_REGISTRATION = true;
        ENABLE_INTERNAL_SIGNIN = false;
        ENABLE_BASIC_AUTHENTICATION = false;

        DEFAULT_KEEP_EMAIL_PRIVATE = true;
        DEFAULT_USER_VISIBILITY = "limited";
        DEFAULT_ORG_VISIBILITY = "limited";
        DEFAULT_ORG_MEMBER_VISIBLE = true;
        ENABLE_NOTIFY_MAIL = true;
      };

      oauth2_client = {
        ENABLE_AUTO_REGISTRATION = true;
        USERNAME = "preferred_username";
      };

      openid = {
        ENABLE_OPENID_SIGNIN = false;
        ENABLE_OPENID_SIGNUP = false;
      };

      mailer = {
        ENABLED = true;
        PROTOCOL = "smtp+starttls";
        SMTP_ADDR = "smtp.eu.mailgun.org";
        SMTP_PORT = 587;
        FROM = "pompomgit <no-reply@mail.${config.domain}>";
      };

      security = {
        REVERSE_PROXY_TRUSTED_PROXIES = "127.0.0.0/8,::1/128";
        REVERSE_PROXY_LIMIT = 2;
      };

      ui = {
        DEFAULT_THEME = "void-iridescent";
        THEMES = lib.concatStringsSep "," (
          voidThemes
          ++ [
            "forgejo-auto"
            "forgejo-light"
            "forgejo-dark"
            "gitea-auto"
            "gitea-light"
            "gitea-dark"
            "forgejo-auto-deuteranopia-protanopia"
            "forgejo-light-deuteranopia-protanopia"
            "forgejo-dark-deuteranopia-protanopia"
            "forgejo-auto-tritanopia"
            "forgejo-light-tritanopia"
            "forgejo-dark-tritanopia"
          ]
        );
      };

      actions.ENABLED = true;
      packages.ENABLED = true;
      session.COOKIE_SECURE = true;
      api.ENABLE_SWAGGER = false;
      other.SHOW_FOOTER_VERSION = false;
      log.LEVEL = "Warn";
    };
  };

  systemd.tmpfiles.rules =
    map (dir: "d '${cfg.customDir}/${dir}' 0750 ${cfg.user} ${cfg.group} - -") [
      "templates"
      "templates/custom"
      "templates/user"
      "templates/user/auth"
      "templates/user/settings"
      "templates/user/settings/security"
      "public"
      "public/assets"
      "public/assets/css"
      "public/assets/fonts"
      "public/assets/img"
    ]
    ++ lib.mapAttrsToList (path: file: "L+ '${cfg.customDir}/${path}' - - - - ${file}") customFiles;

  systemd.services.forgejo = {
    restartTriggers = lib.attrValues customFiles;

    serviceConfig.LoadCredential = [ "pocket-id-secret:/etc/secret/forgejo/pocket-id-secret" ];

    preStart = lib.mkAfter ''
      source_id=$(${lib.getExe cfg.package} admin auth list | grep -P '^\d+\tPocket ID\t' | cut -f1 || true)
      if [ -n "$source_id" ]; then
        action=(update-oauth --id "$source_id")
      else
        action=(add-oauth)
      fi
      ${lib.getExe cfg.package} admin auth "''${action[@]}" \
        --name "Pocket ID" \
        --provider openidConnect \
        --key 71e170d4-0516-4838-8fc6-1325ac945600 \
        --secret "$(cat "$CREDENTIALS_DIRECTORY/pocket-id-secret")" \
        --auto-discover-url "https://id.${config.domain}/.well-known/openid-configuration" \
        --scopes email --scopes profile
    '';
  };

  services.anubis.instances.forgejo.settings = {
    TARGET = "http://127.0.0.1:${toString port}";
    BIND_NETWORK = "tcp";
    BIND = "127.0.0.1:${toString anubisPort}";
    METRICS_BIND_NETWORK = "tcp";
    METRICS_BIND = "127.0.0.1:${toString anubisMetricsPort}";
    OG_PASSTHROUGH = true; # link previews
  };

  # Reverse proxy
  services.caddy.virtualHosts.${domain}.extraConfig = ''
    @machines path /api/* /v2 /v2/* */info/refs */git-upload-pack */git-receive-pack */info/lfs/*
    handle @machines {
      reverse_proxy 127.0.0.1:${toString port} {
        header_up X-Real-IP {remote_host}
      }
    }

    handle {
      reverse_proxy 127.0.0.1:${toString anubisPort} {
        header_up X-Real-IP {remote_host}
      }
    }
  '';

  networking.firewall = {
    allowedTCPPorts = [
      22
      80
      443
    ];
    allowedUDPPorts = [ 443 ];
  };
}
