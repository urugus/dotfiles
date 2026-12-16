{
  description = "Dotfiles for macOS and Linux";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-26.11/nixexprs.tar.zst";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nix-darwin, ... }:
    let
      mac = { dev, desktop }: upgrade: nix-darwin.lib.darwinSystem {
        specialArgs = { inherit dev desktop; };
        modules = [
          ./darwin.nix
          { homebrew.onActivation = { inherit upgrade; autoUpdate = upgrade; }; }
        ];
      };
      linux = system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          common = import ./common.nix { inherit pkgs; };
        in {
          default = pkgs.buildEnv {
            name = "dotfiles";
            paths = common.packages ++ common.fonts ++ (with pkgs; [
              fontconfig
              fontconfig.out
              gcc
              gnumake
              (python3.withPackages (ps: [ ps.pip ]))
            ]);
            pathsToLink = [ "/bin" "/etc/fonts" "/share/fonts" "/share/man" "/share/zsh" ];
          };
        };
    in {
      darwinConfigurations = nixpkgs.lib.concatMapAttrs (name: features: {
        "${name}" = mac features false;
        "${name}-update" = mac features true;
      }) {
        mac = { dev = true; desktop = true; };
        mac-minimal = { dev = false; desktop = false; };
        mac-dev = { dev = true; desktop = false; };
        mac-desktop = { dev = false; desktop = true; };
      };
      packages = nixpkgs.lib.genAttrs [ "aarch64-linux" "x86_64-linux" ] linux // {
        aarch64-darwin.darwin-rebuild = nix-darwin.packages.aarch64-darwin.darwin-rebuild;
      };
    };
}
