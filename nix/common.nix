{ pkgs }:
{
  packages = with pkgs; [
    bat
    curl
    deno
    direnv
    fd
    fzf
    gh
    git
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
