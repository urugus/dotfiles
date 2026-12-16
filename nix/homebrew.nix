{ lib, dev, desktop, ... }:
{
  homebrew = lib.mkIf (dev || desktop) {
    enable = true;
    onActivation.cleanup = "none";

    brews = lib.optionals dev [
      "bzt"
      "docker-completion"
      "double-conversion"
      "gcc"
      "gdbm"
      "libpq"
      "mvfst"
      "node@22"
      "openssl@3"
      "openssl@4"
      "python@3.13"
      "python@3.15"
      "rbenv"
      "solargraph"
    ] ++ lib.optionals desktop [
      "daipeihust/tap/im-select"
      "neovide"
    ];

    casks = [ "1password-cli" ] ++ lib.optionals dev [
      "android-commandlinetools"
      "gcloud-cli"
      "ngrok"
      "suzuki-shunsuke/pinact/pinact"
      "temurin@21"
    ] ++ lib.optionals desktop [
      "aquaskk"
      "bettershot"
      "chatgpt"
      "discord"
      "docker-desktop"
      "duet"
      "ghostty"
      "google-chrome"
      "grishka/grishka/neardrop"
      "jordanbaird-ice"
      "keycastr"
      "linearmouse"
      "music-decoy"
      "neovide-app"
      "nikitabobko/tap/aerospace"
      "notion"
      "obsidian"
      "orbstack"
      "qmk-toolbox"
      "raycast"
      "tailscale-app"
      "typora"
      "unity-hub"
      "urugus/tap/nextroom"
      "urugus/tap/pullbell"
      "vivaldi"
      "wezterm"
      "zoom"
    ];
  };
}
