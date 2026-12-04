{ public-keys, pkgs, ... }:
{
  services.openssh = {
    enable = true;
    openFirewall = true;
    hostKeys = [
      {
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
        type = "mldsa44-ed25519";
      }
    ];
    authorizedKeysInHomedir = false;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [
        "constexpr12"
        "nixremote"
      ];
      MaxAuthTries = 3;
      PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
      KexAlgorithms = [ "mlkem768x25519-sha256" ];
    };
  };
  users.users."constexpr12".openssh.authorizedKeys.keys = with public-keys; [
    constlaptoptuf.constexpr12.mldsa44-ed25519
    s25.u0_a153.mldsa44-ed25519
  ];

  # Dedicated account for nix builds offloaded from the laptop. nix
  # trusted-users is effectively root-equivalent toward the nix daemon, so
  # it is granted only to this account, whose sole key lives in the
  # laptop's /root/.ssh — never to the interactive user.
  users.users.nixremote = {
    isSystemUser = true;
    group = "nixremote";
    home = "/var/lib/nixremote";
    createHome = true;
    shell = pkgs.bashInteractive;
    openssh.authorizedKeys.keys = with public-keys; [
      constlaptoptuf.root.mldsa44-ed25519
    ];
  };
  users.groups.nixremote = { };
  nix.settings.trusted-users = [ "nixremote" ];
}
