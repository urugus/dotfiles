{ pkgs }:
{
  packages = with pkgs; [
    bat
    curl
    delta
    deno
    direnv
    fd
    fzf
    gh
    git
    git-lfs
    jq
    lazygit
    lua
    luarocks
    mise
    neovim
    nodejs
    ripgrep
    shellcheck
    stylua
    tig
    tmux
    tree
    tree-sitter
    unzip
    wget
    yazi
    zellij
    zoxide
    zsh
  ];

  fonts = with pkgs; [
    fira-code
    nerd-fonts.hack
    plemoljp
    plemoljp-nf
    udev-gothic
  ];
}
