{
  self,
  inputs,
  ...
}:
let
  hmModule = inputs.home-manager.nixosModules.home-manager;
  nixosSystem =
    hostconf:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs.public-keys = import (self + "/public-keys.nix");
      modules = [
        hmModule
        inputs.status-api.nixosModules.default
        (self + "/configuration.nix")
        hostconf
        {
          nixpkgs.overlays = [
            inputs.nur.overlays.default
            self.overlays.default
          ];
        }
      ];
    };
in
{
  flake.nixosConfigurations = {
    constDesktop = nixosSystem (self + "/configurations/constDesktop");
    constLaptopTUF = nixosSystem (self + "/configurations/constLaptopTUF");
  };
}
