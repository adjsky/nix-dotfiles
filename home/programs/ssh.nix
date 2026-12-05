{ config }:
let
  personal = {
    IdentityFile = config.sops.secrets."ssh/pers/private_key".path;
    IdentitiesOnly = true;
  };
  work = {
    IdentityFile = config.sops.secrets."ssh/work/private_key".path;
    IdentitiesOnly = true;
  };
in
{
  enable = true;
  enableDefaultConfig = false;

  settings = {
    "github-pers" = personal // {
      HostName = "ssh.github.com";
      Port = 443;
    };

    "github-work" = work // {
      HostName = "ssh.github.com";
      Port = 443;
    };

    "adjika.dev" = personal // {
      HostName = "195.200.29.83";
      User = "root";
    };

    "vps" = personal // {
      HostName = "62.84.96.232";
      User = "root";
    };

    "realme" = personal // {
      HostName = "127.0.0.1";
      Port = 2222;
      User = "adjika";
      ProxyJump = "vps";
      HostKeyAlias = "realme";
    };
  };
}
