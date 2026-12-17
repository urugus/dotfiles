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
    (pkgs.callPackage ./gh.nix { })
    git
    git-lfs
    jq
    lazygit
    lua
    luarocks
    mise
    (neovim.override {
      # Keep language servers on Neovim's PATH without shadowing project tools in the shell.
      extraMakeWrapperArgs = "--prefix PATH : ${lib.makeBinPath [
        astro-language-server
        lua-language-server
        pyright
        rust-analyzer
        terraform-ls
        typescript-language-server
      ]}";
    })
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
