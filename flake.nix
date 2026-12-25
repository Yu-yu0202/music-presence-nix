{
  description = "Music Presence for NixOS and Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      overlay = final: _prev: {
        music-presence = final.callPackage ./package.nix { };
      };
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ overlay ];
        config.allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "music-presence";
      };
    in
    {
      overlays.default = overlay;
      packages.${system} = {
        inherit (pkgs) music-presence;
        default = pkgs.music-presence;
      };
    };
}
