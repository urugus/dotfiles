{ lib, pkgs, dev, desktop, ... }:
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

  environment.pathsToLink = lib.optionals desktop [ "/share/skk" ];
  environment.systemPackages = common.packages
    ++ lib.optionals dev (import ./darwin-packages.nix { inherit pkgs; })
    ++ lib.optionals desktop (with pkgs; [ duti jankyborders mas neovim-remote ])
    ++ lib.optionals desktop (with pkgs.skkDictionaries; [ l jinmei fullname station mazegaki ]);
  fonts.packages = lib.optionals desktop common.fonts;

  system.defaults = lib.mkIf desktop {
    finder = {
      ShowStatusBar = true;
      FXPreferredViewStyle = "Nlsv";
    };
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
