{ lib, pkgs, ... }:
let
  common = import ./common.nix { inherit pkgs; };
  user = builtins.getEnv "SUDO_USER";
in {
  imports = [ ./homebrew.nix ];
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfreePredicate = pkg: lib.getName pkg == "claude-code";
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  system.stateVersion = 6;
  system.primaryUser =
    if user == "" || user == "root" then throw "Run setup.sh as your regular macOS user"
    else user;

  environment.systemPackages = common.packages ++ import ./darwin-packages.nix { inherit pkgs; };
  fonts.packages = common.fonts;

  system.defaults = {
    NSGlobalDomain = {
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      "com.apple.trackpad.scaling" = 3.0;
    };
    dock = {
      autohide = true;
      largesize = 65;
      magnification = true;
      orientation = "right";
    };
  };
}
