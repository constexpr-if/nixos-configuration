{ inputs, self, ... }:
{
  perSystem =
    {
      system,
      ...
    }:
    let
      pkgs-unstable = import inputs.nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [ self.overlays.default ];
        config.allowUnfree = true;
      };

      overlayAttrs = with pkgs-unstable; {
        inherit claude-code;
        status-web-frontend = inputs.status-web.packages.${system}.default;
      };
    };
}
