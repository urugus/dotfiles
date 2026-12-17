# 新しい環境のセットアップ

対象は Apple Silicon Mac と Linux（x86_64 / aarch64）です。初回導入と再適用には **`./setup.sh --install`** を使います。Nix や Homebrew の事前インストールは不要です。

## 1. OS の準備

### Apple Silicon Mac

管理者権限を使えるユーザーでログインし、通常のターミナルで Command Line Tools をインストールします。すでに導入済みなら次へ進めます。

```sh
xcode-select --install
```

インストール完了後に `xcode-select -p` でパスが表示されることを確認します。[Nix 公式の対応環境](https://nixos.org/download/) に合わせて macOS 14 以降を使ってください。全構成では Nix の依存関係だけで展開後約 15 GiB、minimal では約 3 GiB を使う見込みです。GUI アプリやビルド用の空き容量も確保してください。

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

### Mac の構成を選ぶ

| コマンド | 導入するもの |
| --- | --- |
| `./setup.sh --install minimal` | 共通 CLI、Git、Zsh、Neovim。Homebrew は不要 |
| `./setup.sh --install dev` | minimal と開発用 CLI、言語ツール、AI CLI、開発用 Homebrew パッケージ |
| `./setup.sh --install desktop` | minimal と GUI アプリ、フォント、AquaSKK、Finder・Dock などの設定 |
| `./setup.sh --install` | 全構成（dev と desktop の両方） |

構成は実行ごとに指定します。更新でも同じ名前を付けます（例 `./setup.sh --update dev`）。省略すると全構成です。小さい構成に切り替えると、対象外の Nix パッケージは新しいシステム世代から外れます。Homebrew のアプリや過去に適用した macOS の設定は自動で元に戻りません。Linux は従来どおり引数なしの共通構成です。

### 全構成で行うこと

- 前提条件を確認し、Nix がなければ公式のマルチユーザー版を導入します。Mac では `/opt/homebrew` に Homebrew も準備します。どちらもインストーラーの SHA-256 を照合してから実行します。
- [flake.lock](nix/flake.lock) のバージョンで [共通 CLI とフォント](nix/common.nix) を導入します。Mac は [nix-darwin](https://github.com/nix-darwin/nix-darwin) の `darwin-rebuild switch` を sudo で実行し、[追加 CLI](nix/darwin-packages.nix)、Homebrew、Finder のリスト表示とステータスバー、キーリピート、Dock、トラックパッドも設定します。Linux はユーザー専用の Nix プロファイルを作ります。
- `~/.zshenv` と `~/.config/` の各設定をリンクし、Git の共有設定を読み込むようにします。既存ファイルは上書きしません。最後に `doctor` がリンクを検査します。

個人設定を移行する場合は、起動前に「個人設定を 1Password から復元する」を参照してください。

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
- 開発環境では Rust の新規導入時に `rustup default stable` を実行します。既存の設定やツールチェーンは保持します。
- Claude Code と Codex 本体は Nix で管理します。Claude Code に限定して非自由ライセンスのパッケージを許可しています。認証は各 CLI の初回起動で行います。
- Ruby、Node.js、Flutter のプロジェクト別バージョンは信頼できるプロジェクトのルートで `mise install` し、`mise exec -- コマンド` で利用します。Terraform は `.terraform-version` のあるディレクトリで `tenv terraform install` を実行します。バージョン指定がなければ必要なバージョンを明示します。
- `mise run gav` で actionlint を実行できます。`mise run ga` は act でワークフローを実行するため、信頼できるリポジトリで Docker を起動してから使います。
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

Mac では Nix で SKK の基本辞書（L）、人名、姓名、駅名、交ぜ書きの 5 辞書を用意します。`~/Library/Application Support/AquaSKK/` にリンクし、AquaSKK と Neovim の skkeleton で共有します。既存の同名ファイルは保持します。Nix 版に切り替えるときは既存のシステム辞書だけを退避して再適用してください。個人辞書やバックアップは Git で管理せず、シェル起動時の同期も行いません。旧 yaskkserv2 は不要です。

## 個人設定を 1Password から復元する

初回の `--install` 後、対象アプリを開く前に必要な設定を復元します。自動セットアップからは保管庫を読みません。未導入なら [1Password デスクトップ](https://1password.com/downloads) を用意し、サインインして、[CLI 連携](https://developer.1password.com/docs/cli/app-integration/) を有効にします。Mac 以外や最小構成で `op` がない場合は先に 1Password CLI を導入してください。

1. `op whoami` でアカウントを確認します。以下は個人用保管庫の名前が `Private` の場合です。複数アカウントでは先に `OP_ACCOUNT` を指定します。
2. Zsh で次の関数を定義し、下の一覧から必要な行だけを実行します。親ディレクトリのリンクと既存のファイルは上書きしません。既存環境では内容を比較し、特に学習辞書は手動で統合します。

```sh
restore_document() (
  set -eu
  umask 077
  local dest="$HOME/$2" dir="$HOME/${2%/*}"
  [[ "$2" == */* ]] || dir="$HOME"
  if [[ -e "$dest" || -L "$dest" || -L "$dir" || -L "$HOME/.config" ]]; then
    echo "skip $dest" >&2
    return 1
  fi
  mkdir -p "$dir"
  op document get "dotfiles/$1" --vault Private --out-file "$dest" --file-mode 0600
)
```

```sh
restore_document gitconfig.user .gitconfig.user
restore_document ssh-config .ssh/config
restore_document zshenv.local .zshenv.local
restore_document gwq.toml .config/gwq/config.toml
restore_document herdr.toml .config/herdr/config.toml
restore_document bordersrc .config/borders/bordersrc && chmod 700 ~/.config/borders/bordersrc
restore_document linearmouse.json .config/linearmouse/linearmouse.json
restore_document skk-jisyo .skk-jisyo
restore_document skk-jisyo.utf8 "Library/Application Support/AquaSKK/skk-jisyo.utf8"
```

3. シェルや Borders が実行するファイルは信頼できる内容か確認してから起動します。gwq の作業ディレクトリ、LinearMouse のデバイス指定、SSH のパスも新しい Mac に合わせてください。Herdr のソケット・ログ・セッションは移行しません。
4. SSH 秘密鍵は [1Password SSH エージェント](https://developer.1password.com/docs/ssh/agent/) で管理します。利用する鍵を 1Password の SSH Key 項目に登録し、エージェントを有効にして公開鍵が利用できることを確認します。SSH 設定の復元だけでは鍵は移りません。接続確認まで旧環境の鍵を保管してください。
5. GitHub CLI、AWS、Google Cloud、Claude Code、Codex は新しい端末で再ログインします。トークンやキーチェーンはコピーしません。Raycast はアプリの同期機能か設定エクスポートで移行し、書き出したファイルは個人用保管庫に保管します。

書類は保存時点のコピーです。移行直前に変更があれば [op document edit](https://developer.1password.com/docs/cli/reference/management-commands/document/) で対応する書類を更新します。たとえば `op document edit dotfiles/zshenv.local ~/.zshenv.local --vault Private` を使います。Git の書類には氏名・メールを含む `[user]` だけを保存し、認証情報や端末固有のパスを含む `~/.gitconfig` 全体は保存しません。

## Git

共有設定は Neovim、delta、zdiff3 と Git LFS を使用します。`~/.gitconfig.user` に保存した氏名・メールは共有設定から読み込みます。既存の `~/.gitconfig` の値が優先される場合は `git config --show-origin --get user.email` で確認してください。リンクのみ行う場合は Git LFS と delta も用意します。

## 再適用と更新

`cd ~/dotfiles` で作業ツリーに移動してから実行してください。

| 目的 | コマンド |
| --- | --- |
| 最新のリポジトリ構成を反映 | `git pull --ff-only && ./setup.sh --install` |
| リンクと Git の共有設定だけを再作成 | `./install_scripts/dotinstaller.sh link` |
| リンクだけを検査 | `./install_scripts/dotinstaller.sh doctor` |
| 移行後の環境を検査 | `./install_scripts/dotinstaller.sh doctor full` |
| Nix の依存バージョンを更新し、Mac では Homebrew の対象も更新 | `./setup.sh --update` |

`doctor full` はリンク、Nix ストア、管理下の共通 CLI、Mac で有効な SKK 辞書の欠落をエラーにします。Git の氏名・メール設定、SSH・GitHub CLI などのファイルの有無、1Password SSH エージェントのソケット、個人辞書、Homebrew の同名コマンドについては警告のみです。認証の有効性や保管庫の中身は調べません。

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

## Neovim

[設定](.config/nvim) / [プラグイン一覧](.config/nvim/lua/rc/plugins) / [固定バージョン](.config/nvim/lazy-lock.json)

- `./setup.sh --install` で Neovim 専用の PATH に Astro、Lua、Python、Rust、Terraform、TypeScript の言語サーバーを追加します。追加ツールは `:Mason` で手動管理できます。`:LspInstall` と起動時の自動インストールは廃止しました。
- プロジェクトの `.lazy.lua` とプラグイン側のパッケージ定義は読み込みません。追加の依存は dotfiles のプラグイン一覧で管理します。
- [backupskip の対象](.config/nvim/lua/rc/option.lua) は永続 Undo と Yanky の履歴から除外します。対象ファイル内でコピーや削除をすると、以後そのセッションでは共有レジスタを ShaDa に保存しません。編集中の貼り付けと通常ファイルの Yanky 履歴は使えます。過去の保存内容や OS のクリップボードは消去しません。

### プラグイン更新

[週次の更新提案](.github/workflows/neovim-updates.yml) は GitHub のメタデータだけを使います。リポジトリの最終 push から7日以上経過し、現在の SHA から履歴がつながる更新を最大3件ずつ Draft PR にします。移転・アーカイブ済みリポジトリは除外します。lazy.nvim、Mason、nvim-treesitter、denops.vim、skkeleton は手動更新です。

1. PR の比較リンクから変更内容、メンテナ、外部通信、インストール処理を確認します。待機期間や CI の成功は安全性を保証しません。
2. 内容を確認してから Ready for review にすると、読み取り専用の Neovim CI が候補を実行します。GitHub が実行の承認を求める場合があります。
3. stable・nightly の結果を確認して手動でマージします。手元では変更を取り込み、Neovim で `:Lazy restore` を実行します。

`scripts/check-neovim.sh` は一時環境で固定コミットを取得して検証します。未確認の候補には使わないでください。通常のプラグインのほか、Tree-sitter のパーサーや Mason の追加ツールにも、それぞれ配布元への信頼が必要です。

## CUI

- zsh
- [CLI とフォント](nix/common.nix) / [macOS 用パッケージ](nix/homebrew.nix)
- [ghostty](https://ghostty.org/docs)
  - [config](https://github.com/urugus/dotfiles/tree/master/.config/ghostty)
- たまに気分で [neovide](https://neovide.dev)
