{
  imports = [ ./hardware-configuration.nix ];
  home-manager.users.constexpr12 = {
    home.stateVersion = "25.05";
  };
  networking.hostName = "constLaptopTUF";
  # Offload builds to the desktop over the tailnet. The connecting identity
  # is the laptop's nix-daemon (root), keyed by /root/.ssh/id_mldsa44_ed25519 and
  # accepted only by the desktop's key-scoped `nixremote` account.
  nix.distributedBuilds = true;
  nix.settings.builders-use-substitutes = true;
  nix.buildMachines = [
    {
      hostName = "constdesktop";
      system = "x86_64-linux";
      protocol = "ssh-ng";
      sshUser = "nixremote";
      sshKey = "/root/.ssh/id_mldsa44_ed25519";
      maxJobs = 6;
      speedFactor = 2;
      supportedFeatures = [
        "big-parallel"
        "kvm"
        "nixos-test"
      ];
    }
  ];
  # Pull what the desktop already built (unfree apps, host-local
  # config) straight from its harmonia cache instead of routing each
  # missing path through the remote builder. priority=50 keeps it behind
  # cache.nixos.org (40), so ordinary nixpkgs lookups don't pay the extra
  # hop. The desktop may be hibernated: a short connect-timeout keeps the
  # dead substituter from stalling a switch, and fallback lets nix build
  # instead of aborting when a listed cache can't serve a path.
  nix.settings = {
    substituters = [ "http://constdesktop:5000?priority=50" ];
    trusted-public-keys = [ "constdesktop-1:X7Gocs2tpe9R/4Xnxqp3+M43u0B/Omkm47+kthvt0WM=" ];
    connect-timeout = 5;
    fallback = true;
  };
  programs.ssh.knownHosts."constdesktop".publicKey =
    "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAwCaRVCr8PYMkxPXYeELSr/RXBs1/tAA8aek3r0N+JoFcabTI5RGNa7nrgJFF/VZ+jFgHWv2Mxk4Lxkyu/7ghjM7vyBKxOy/4SUauYr4mFGzR2rK+NiOhG0XxKqOu+YdXCKfaH6EeOIPzsHgdCsik3VSlU2lMJwLJciq3SBgpx1OoMX5kdVLLM0q7EuoiW7NeZCNnz+NBxXQOTcueI88mCjDWZYJNrF3BQ3pM/I/UbDQw8wLaeN+88n8SmM14r9FBlcsy0zTgNmh0n/tC9SOTFa/TjUJPqUY7nNwIP1fBlkyOtXeasyvSL8XL2GlJa8FHbknaynshcS0Wo3fyI47MNymw9iumg/QsMJSvThIfU7Jhuu9/TxWoE5jdMdrpFv4EXM4PMypUQ5eNVYr6rZm8gW5yQ+BYXpjozuq8EXhSxWCDmxntixQk8ZEFEW056qB0ZaVZSn1ZXclkBg52osozFEa3YbACVNml9cPsKQl+9P2JivgMMPx+TWHE1Ab37JTVfMUR8pp+G0xbllKKWGeu75fTM1AQRjQ1YU2GCsxqSUtMj1yTiiqNt0I1OMgjKFrqxoXJ5Xhl2lsPM3oXxHidgMI8QnbsCrG7VGZqMuW2GXdYysQ88HIHqNsGHdv8i/zbKqqhDvdxm9O0ILaI+ud+XqCv5WKPTl4WBsK1CKg5xoDhI0q1fGZdkO82ky3SagjCGf6uRr1PxYjBL4csP+5iZkscLbntmst9C49kyV3rymf8b6pAIm1Ne/jYvnysjDHX/aPRuZKLoNw3mSxzineC8EaPbt7Ru9yYKyjbTgDfbnLuj/eSEmFkhYmGvBGI5rw+CPTG3+d4fTdNMWZUamt6JIJTGiCBb5AZFMpYQ4sfND1PwWbVyc0hWXTRW1AFZbiSc02wJBeKFrsDqlJOJKCg9OKivzRPw4gn8z0safllz9tkfcu1xgzd3ar5Spr4cR+PyVSdfqUaT2PhIx337M/lemf4Wh6WVDkirZj87KicyVnGlwvIKnjIxqoXNbg3Bbr3c2KqpIoQ4wZUKyKuOKw+XCqRHPzUijaLvDfHvhF9CuT8eZt1GD/OFfLiJbhxf9YA98BB9fg3aetpPYNHOmo+reitQHG9zuZ6J1FSyzfnSM6WPUanncuAG6VI4AlTXUC/aUkDx2mOFRLFkw63HLbZFxG269wkElb+A85JlAGAL+wp5ZSGpQ55GXKl7m7ED8NEYGaiF0Q0laoCDCvu6vxU/zD+Dzw6mK+8L4jPuOfZY6mQM+sPZcZ91oMRSwK1iZNGuf5nscojGdjX8T0e/ZDPEBCasHk/ofSlbOsMpz1Xpw3fVJoJJOtytdqV4PJkhiN8Ea3+5qTzFVSYlvPy0GmKDc/hPy0MAOSkRkkhIhSE4ZhdeQXffCmhoNDsuc6VhzNsquHhvruMTOkkpkxs0DdjgK65Br7hCHy0XI8v5YLQn0qH+ERaZz/bplFJzE6IQUp5E9WzNpR7UTrzZNUElp9yPwIn8BDm5fVRawuXKWW3xmqcu0NDBTcvP0mqeUW/Z9/ufKN37c8os8Kw9hEQb8OmyfAHXsDQSJLueYeizLbMu2KQ+WojDAYRWTlJl1rYp42oSU+67h7JEdsj7O57ZWwLiNB+XzERIi+cwSlluDllENCHAwd8YrQ+VHJL97YX0wLxJ6eCyh6gzveiwwvvCvpXwyNqTFIUe5W8JmicYfsqslv9BIdIqLMBRB1V9Fzjg4IOXcYBXiz+NrnUwBX8FYU3fY1D4diN81tuKbvgGMirZpdx/UOBxPIIs44jgQNZjwXQ";
  system.stateVersion = "24.05";
}
