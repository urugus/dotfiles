{
  description = "Dotfiles for macOS and Linux";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixpkgs-26.11/nixexprs.tar.zst";

  outputs = { nixpkgs, ... }:
    let
      systems = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
    in {
      packages = nixpkgs.lib.genAttrs systems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          common = import ./common.nix { inherit pkgs; };
        in {
          default = pkgs.buildEnv {
            name = "dotfiles";
            paths = common.packages ++ common.fonts ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux
              (with pkgs; [
                fontconfig
                fontconfig.out
                gcc
                gnumake
                (python3.withPackages (ps: [ ps.pip ]))
              ]);
            pathsToLink = [ "/bin" "/etc/fonts" "/share/fonts" "/share/man" "/share/zsh" ];
          };
        });
    };
}
