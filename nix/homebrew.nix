{
  homebrew = {
    enable = true;
    onActivation.cleanup = "none";

    brews = [
      "bzt"
      "daipeihust/tap/im-select"
      "docker-completion"
      "double-conversion"
      "gcc"
      "gdbm"
      "libpq"
      "mvfst"
      "neovide"
      "node@22"
      "openssl@3"
      "openssl@4"
      "python@3.13"
      "python@3.15"
      "rbenv"
      "solargraph"
    ];

    casks = [
      "1password-cli"
      "android-commandlinetools"
      "aquaskk"
      "bettershot"
      "chatgpt"
      "discord"
      "docker-desktop"
      "duet"
      "gcloud-cli"
      "ghostty"
      "google-chrome"
      "grishka/grishka/neardrop"
      "jordanbaird-ice"
      "keycastr"
      "linearmouse"
      "music-decoy"
      "neovide-app"
      "ngrok"
      "nikitabobko/tap/aerospace"
      "notion"
      "obsidian"
      "orbstack"
      "qmk-toolbox"
      "raycast"
      "suzuki-shunsuke/pinact/pinact"
      "tailscale-app"
      "temurin@21"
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
