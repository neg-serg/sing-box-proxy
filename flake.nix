{
  description = "sing-box-proxy — controller for a sing-box SOCKS proxy (on/off/status/refresh/gen/run)";

  # The rev the host repository pins, so a standalone `nix build` here and the
  # host build use the same nixpkgs. Consumers usually pass
  # `inputs.nixpkgs.follows = "nixpkgs"` and ignore this pin.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/113c61690ba6e41a3ad5d24e97c0e34f87667543";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.callPackage ./default.nix { };
          sing-box-proxy = self.packages.${system}.default;
        }
      );

      overlays.default = final: _prev: {
        sing-box-proxy = final.callPackage ./default.nix { };
      };

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-rfc-style);
    };
}
