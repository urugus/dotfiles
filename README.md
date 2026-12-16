# セットアップ

Apple Silicon Mac と Linux（x86_64 / aarch64）で使えます。[共通の CLI とフォント](nix/common.nix) は Nix で管理します。macOS では [追加の CLI](nix/darwin-packages.nix)、フォント、システム設定、[Homebrew のパッケージ](nix/homebrew.nix) を [nix-darwin](nix/darwin.nix) で管理します。

## 初回インストール

- macOS では `xcode-select --install` で Command Line Tools を準備し、インストール完了後に進めます。
- Linux では Bash、Git、curl、CA 証明書、tar、xz が必要です。Nix が未導入の場合は systemd と sudo を使える環境で実行します。
- 管理者権限を使える一般ユーザーで実行します。Nix がなければ [公式インストーラー](https://nixos.org/download/) でマルチユーザー版を、Mac で Homebrew がなければ Homebrew も導入します。両インストーラーは実行前に SHA-256 を照合します。

```sh
git clone https://github.com/urugus/dotfiles.git
cd dotfiles
./setup.sh --install
./install_scripts/dotinstaller.sh doctor
```

クローン先は任意です。ホーム直下の管理対象と `~/.config/` の各設定を作業ツリーにリンクします。既存ファイルや別のリンクは保持します。`doctor` で競合が報告されたら、必要な設定を退避してから `./install_scripts/dotinstaller.sh link` を再実行してください。`~/.config` 自体は実ディレクトリにします。

インストール後にターミナルを開き直してください。ログインシェルは変更しません。Linux で初めて Zsh を使う場合は `"${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/dotfiles/bin/zsh" -l` で起動できます。Zinit とプラグインは初回起動時に取得します。

### macOS での注意点

- フル構成には十分な空き容量が必要です。Nix の依存関係だけで展開後約 14 GiB（現在のロックでの概算）を使います。
- Rust のツールチェーンは rustup で管理します。新規環境で必要な場合は `rustup default stable` を実行してください。
- CLI とフォントは Nix に追加します。Homebrew Bundle は GUI アプリ、開発用ライブラリ、バージョン併用や連携のために必要なツールに使います。外部 tap は記載した個別の formula と cask に信頼を付与します。実行前に [対象一覧](nix/homebrew.nix) を確認してください。
- `postgresql@14` は新規に導入しません。既存のデータベースや Intel 用の `Brewfile.intel` は変更しません。
- App Store のアプリは自動導入しません。サインイン後、取得済みのアプリを選び、下表の ID を使って `mas install 409201541`（Pages）などを実行します。
- [nix/darwin.nix](nix/darwin.nix) のキーリピート、Dock、トラックパッド速度を適用します。AquaSKK の設定をリンクします。入力履歴は設定ファイルに含めず、既存の履歴を保持します。入力ソースはシステム設定で追加してください。

<details>
<summary>App Store のアプリと ID</summary>

| アプリ | ID |
| --- | --- |
| Amphetamine | 937984704 |
| Gifox | 1461845568 |
| Kindle | 302584613 |
| LINE | 539883307 |
| Logic Pro | 634148309 |
| Next Meeting | 1017470484 |
| Pages | 409201541 |
| Remote Mouse | 403195710 |
| RunCatNeo | 6757801838 |
| ScreenTopSecret | 1344491255 |
| Skitch | 425955336 |
| Slack | 803453959 |
| Xcode | 497799835 |

</details>

## 日本語入力

AquaSKK と Neovim の skkeleton はローカルの辞書を使います。個人辞書やバックアップは Git で管理せず、シェル起動時の同期も行いません。旧 yaskkserv2 は不要です。

## 更新と確認

- `./setup.sh --install` は [flake.lock](nix/flake.lock) に固定した環境を再適用します。Mac では固定した `darwin-rebuild` を `sudo` で実行します。Homebrew のバージョンは固定されません。Linux のプロファイルは `$XDG_STATE_HOME/nix/profiles/dotfiles`（既定は `~/.local/state/nix/profiles/dotfiles`）です。
- `./setup.sh --update` は Nix のロックを更新してプロファイルを再構築し、Mac では Homebrew Bundle の対象も更新します。`git diff -- nix/flake.lock` で変更を確認してください。管理外のパッケージは自動削除しません。
- `nix --extra-experimental-features 'nix-command flakes' flake check --no-build --all-systems "path:$PWD/nix"` で全対象の Nix 定義を評価できます。Nix ストアに取り込まれる `nix/` 配下には秘密情報を置かないでください。

# Hardware
 
 ### Keyboard

- [Lalapad](https://booth.pm/ja/items/6669026?srsltid=AfmBOooX4ooJo6bmkYag9PLYvjE8m6VKcu_sCBVIWuu2CLzzob7ZHIBl)

# Components

## Editor

- [neovim](https://neovim.io)
  - [config](https://github.com/urugus/dotfiles/tree/master/.config/nvim) 
  - [plugins](https://github.com/urugus/dotfiles/blob/master/.config/nvim/lua/rc/pluginlist.lua)

## CUI

- zsh
- [CLI とフォント](nix/common.nix) / [macOS 用パッケージ](nix/homebrew.nix)
- [ghostty](https://ghostty.org/docs)
  - [config](https://github.com/urugus/dotfiles/tree/master/.config/ghostty)
- たまに気分で [neovide](https://neovide.dev)
