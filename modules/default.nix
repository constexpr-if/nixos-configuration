# 모든 모듈은 기본값이 꺼짐(enable 옵션)이라 전부 import해도 아무것도
# 켜지지 않는다. 호스트 설정에서 필요한 것만 enable할 것.
{
  imports = [
    ./binary-cache.nix
    ./greetd-sway.nix
    ./kde
    ./status-web
    ./webapps.nix
  ];
}
