# 新しい環境のセットアップ

対象は Apple Silicon Mac と Linux（x86_64 / aarch64）です。初回導入と再適用には **`./setup.sh --install`** を使います。Nix や Homebrew の事前インストールは不要です。

## 1. OS の準備

### Apple Silicon Mac

管理者権限を使えるユーザーでログインし、通常のターミナルで Command Line Tools をインストールします。すでに導入済みなら次へ進めます。

```sh
xcode-select --install
```

インストール完了後に `xcode-select -p` でパスが表示されることを確認します。[Nix 公式の対応環境](https://nixos.org/download/) に合わせて macOS 14 以降を使ってください。現在の構成では Nix の依存関係だけで展開後約 14 GiB に加え、GUI アプリやビルド用の空き容量が必要です。

### Linux

Bash、Git、curl、CA 証明書、tar、xz を準備します。Nix の自動導入には systemd と sudo が必要です。Ubuntu / Debian では次のように準備できます。

```sh
sudo apt-get update
sudo apt-get install -y bash git curl ca-certificates tar xz-utils
```

## 2. クローンして適用

ホームに設定ファイルのリンクを作るため、クローン先はインストール後も残してください。

```sh
git clone https://github.com/urugus/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

Mac では [システム設定](nix/darwin.nix) と [Homebrew の導入対象](nix/homebrew.nix) を先に確認してください。外部 tap の信頼は一覧にある個別の formula と cask に付与します。**一般ユーザーで**実行し、必要なときだけパスワードを入力します。

```sh
./setup.sh --install
```

- 前提条件を確認し、Nix がなければ公式のマルチユーザー版を導入します。Mac では `/opt/homebrew` に Homebrew も準備します。どちらもインストーラーの SHA-256 を照合してから実行します。
- [flake.lock](nix/flake.lock) のバージョンで [共通 CLI とフォント](nix/common.nix) を導入します。Mac は [nix-darwin](https://github.com/nix-darwin/nix-darwin) の `darwin-rebuild switch` を sudo で実行し、[追加 CLI](nix/darwin-packages.nix)、Homebrew、キーリピート、Dock、トラックパッドも設定します。Linux はユーザー専用の Nix プロファイルを作ります。
- `~/.zshenv` と `~/.config/` の各設定をリンクし、Git の共有設定を読み込むようにします。既存ファイルは上書きしません。最後に `doctor` がリンクを検査します。

## 3. 起動を確認

Mac ではターミナルを開き直します。Linux では以下で Zsh を起動できます。ログインシェルは自動変更しません。初回起動時に Zinit とプラグインを取得します。

```sh
"${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/dotfiles/bin/zsh" -l
```

新しい Zsh で次のコマンドを実行します。Mac では `nvim` が `/run/current-system/sw/bin`、Linux では `nix/profiles/dotfiles/bin` 配下にあれば、Nix で導入したものを使えています。

```sh
command -v nix nvim
nvim --version
```

### Mac で必要に応じて行うこと

- AquaSKK の設定はリンク済みです。システム設定の「キーボード」から入力ソースを追加してください。
- Rust を使う場合は `rustup default stable` を実行します。
- App Store はサインイン後に必要なアプリだけを導入します。取得済みの Pages なら `mas install 409201541` です。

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

## Git

共有設定は Neovim、delta、zdiff3 と Git LFS を使用します。`~/.gitconfig.user` に保存した氏名・メールは共有設定から読み込みます。既存の `~/.gitconfig` の値が優先される場合は `git config --show-origin --get user.email` で確認してください。リンクのみ行う場合は Git LFS と delta も用意します。

## 再適用と更新

`cd ~/dotfiles` で作業ツリーに移動してから実行してください。

| 目的 | コマンド |
| --- | --- |
| 最新のリポジトリ構成を反映 | `git pull --ff-only && ./setup.sh --install` |
| リンクと Git の共有設定だけを再作成 | `./install_scripts/dotinstaller.sh link` |
| リンクだけを検査 | `./install_scripts/dotinstaller.sh doctor` |
| Nix の依存バージョンを更新し、Mac では Homebrew の対象も更新 | `./setup.sh --update` |

`--install` はロックを維持します。Homebrew のバージョンはロック対象外で、通常の再適用では一括アップグレードしません。管理外パッケージや既存のデータベース、Intel 用の `Brewfile.intel` は削除しません。`--update` 後は `git diff -- nix/flake.lock` で変更を確認し、他のマシンに配布する場合はロックもコミットしてください。`nix/` は Nix ストアにコピーされるため、秘密情報は置かないでください。

## 旧レイアウトからの移行

Git と GitHub CLI は追跡対象のファイルだけをリンクします。`~/.config/git` と `~/.config/gh` が旧チェックアウトへのリンクなら、リンク先の `hosts.yml` や個人設定を先に確認します。アプリを終了し、ディレクトリのリンクだけを外して同名の実ディレクトリを作り、個人設定をそこに移してください。認証情報は Git に追加しません。その後 `./install_scripts/dotinstaller.sh link` と `./install_scripts/dotinstaller.sh doctor` を実行します。

## 途中で止まった場合

- **リンクの競合** — `doctor` が示した既存ファイルの内容を確認し、必要な設定を退避してから `link` と `doctor` を順に実行します。`~/.config` 自体は実ディレクトリにします。
- **インストールの中断** — 原因を解消して同じ作業ツリーで `./setup.sh --install` を再実行します。nix-darwin が既存の `/etc` ファイルを検出した場合は、表示されたファイルと退避手順を確認してください。
- **更新後の不具合** — Git で動作確認済みの Nix 定義とロックに戻し、`./setup.sh --install` を再実行します。Homebrew アプリや個人データのバージョンは戻りません。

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
