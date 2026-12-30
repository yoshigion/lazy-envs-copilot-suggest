# 開発環境のセットアップと使い方

C/C++・Python・Rust・Ruby・Lua の開発とコードリーディング、AsciiDoc・Markdown の文書作成、Claude Code の利用を、WSL2 と Ubuntu PC で同じ設定にするための手順です。

## 前提

| 対象 | 管理方法 |
|---|---|
| Neovim | `/opt/neovim/` に tarball を展開（`/opt/neovim/nvim-linux-x86_64`） |
| Ruby / Node.js / Python | rbenv / nvm / pyenv |
| Rust | rustup（無ければ `install.sh` が導入） |

使う版は `setup/versions.env` に書いてあります。`install.sh` は、足りない版だけを rbenv・nvm・pyenv で導入します。既定の版（global / default）は、未設定のときだけ設定し、設定済みなら変更しません。

## 導入

```bash
cd ~/.config/nvim
setup/install.sh          # apt と /opt/neovim の更新では sudo を使う
test/run.sh               # 5言語のジャンプ・補完と、文書の校正を自動で確認
```

`install.sh` は何度実行しても安全です。一部だけ実行するときは `setup/install.sh --only clangd,ctags` のように指定します。

### 2台目（Ubuntu PC）

rbenv・nvm・pyenv が入っていなければ、先に導入します。

```bash
# nvm / rbenv / pyenv
curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.42.0/install.sh | bash
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
git clone https://github.com/pyenv/pyenv.git ~/.pyenv

cat >> ~/.bashrc <<'RC'
export PATH="/opt/neovim/nvim-linux-x86_64/bin:$HOME/.local/bin:$HOME/.rbenv/bin:$HOME/.pyenv/bin:$PATH"
eval "$(rbenv init - bash)"
eval "$(pyenv init - bash)"
[ -f ~/.cargo/env ] && . ~/.cargo/env
RC
```

端末を開き直してから、次を実行します。Ruby と Python のビルドがあるため、初回は10分以上かかることがあります。

```bash
git clone <このリポジトリのURL> ~/.config/nvim
cd ~/.config/nvim && setup/install.sh && test/run.sh
```

### 2台の版を揃えて更新する

プラグインの版は `lazy-lock.json`、ツールの版は `setup/versions.env` で固定しています。

1. 一方で `:Lazy update` または `versions.env` の書き換えと `setup/install.sh` を実行し、`test/run.sh` で確認して commit する。
2. もう一方で `git pull && setup/install.sh` を実行する。

Neovim は、`versions.env` の版のほうが新しいときだけ入れ替えます。前の版は `/opt/neovim/nvim-linux-x86_64.v<版>` に残します。

## 定義ジャンプ

`gd` と `<C-]>` は、次の順に答えを探します。どこで見つけたかは画面下に表示されます。

| 段 | 仕組み | 担当する場面 |
|---|---|---|
| 1 | LSP | 型とスコープを解析した正確なジャンプ |
| 2 | ctags | LSP が答えられないとき。タグは自動生成し、`~/.cache/nvim/tags` に置く |
| 3 | ripgrep | どちらにも無いとき。プロジェクト全体を単語検索する |

C/C++ では、ビルド情報が無いと clangd はヘッダの宣言までしか案内できません。その場合は ctags が知っている実装（.c / .cpp）を優先します。

| キー | 動作 |
|---|---|
| `gd` / `<C-]>` | 定義へ。定義の上で押すと、使われている場所の一覧 |
| `<C-t>` / `<C-o>` | 元の場所へ戻る |
| `<leader>p` | 定義をその場で覗く（`q` で閉じる） |
| `grr` / `gri` / `grt` | 参照の一覧 / 実装へ / 型の定義へ |
| `grc` / `gro` | 呼び出し元 / 呼び出し先 |
| `grh` | 派生クラスの一覧 |
| `gO` / `<leader>fs` | ファイル内のシンボル / プロジェクト全体のシンボル |
| `<leader>h` | ヘッダ ⇔ ソース（C/C++） |
| `<leader>i` | `:JumpInfo`。ジャンプできない原因の診断 |
| `<leader>=` / `<leader>ca` / `grn` | 整形 / コードアクション / 名前の変更 |

### C/C++ のビルド情報を用意する

参照の一覧、呼び出し階層、マクロの解釈を正確にするには、`compile_commands.json` が必要です。

```bash
cmake -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON   # CMake の場合
bear -- make                                        # Make の場合（make clean の後に実行する）
```

`/opt` 以下のクロスコンパイラ（`arm-none-eabi-gcc` など）は、include パスの問い合わせ先として登録済みです。別の場所にある場合は `lsp/clangd.lua` の `--query-driver` に追加します。

#### Buildroot でビルドする TF-A の場合

`qemu_aarch64_sbsa_defconfig` に `BR2_TARGET_ARM_TRUSTED_FIRMWARE_BL31=y` を加えた構成で、BL31 を中心に読むための手順です。フォルダ名の `v2.12` は、Buildroot でビルドする TF-A の版に合わせます。

まず、ツールチェーンなどの依存パッケージを通常どおりビルドし、TF-A 本体のビルドだけを `bear` で記録します。最初から `bear -- make` を実行すると、TF-A 以外のビルドも記録され、途中のファイルが数百 MB を超えることがあります。

```bash
cd <Buildroot のフォルダ>
make arm-trusted-firmware-configure     # 依存パッケージのビルドと TF-A の展開（初回は時間がかかる）
bear --output output/build/arm-trusted-firmware-v2.12/compile_commands.json -- make arm-trusted-firmware-build
```

TF-A をビルド済みのときや、設定を変えて作り直すときは、先に `make arm-trusted-firmware-dirclean` を実行します。`bear` は、実際にコンパイルしたファイルしか記録しないためです。このコマンドは TF-A のフォルダごと削除するので、その中で編集した内容も消えます。

次に、BL31 の設定が先頭に来るように並べ替えます。BL1・BL2・BL31 で共用するファイルは設定ごとに記録され、clangd はそのうち先頭のものを使います。並べ替えないと、共用のファイルが BL1 などの設定で解析されることがあります。

```bash
cd output/build/arm-trusted-firmware-v2.12
python3 - <<'EOF'
import json
p = "compile_commands.json"
d = json.load(open(p))
d.sort(key=lambda e: "-DIMAGE_BL31" not in e["arguments"])
json.dump(d, open(p, "w"), indent=1)
EOF
```

最後に、TF-A のフォルダで Neovim を起動します。`:JumpInfo` の「ビルド情報」が `○` なら準備は完了です。

```bash
nvim bl31/bl31_main.c
```

Buildroot のフォルダで起動すると、`output/` が `.gitignore` の対象なので、`<leader>fg` と `<leader>fw` で TF-A のファイルが見つかりません。

アセンブラ（`.S`）で書かれた関数は、`gd` ではヘッダの宣言までしか移動できません。関数名の上で `<leader>fw` を押すか、`<leader>fg` の入力欄に関数名を入れて、`func 関数名` の行を探します。`<leader>fw` で機種ごとの同名の関数が並ぶときは、続けて `qemu` と入力して絞り込みます。たとえば `plat_my_core_pos` の定義は、`plat/qemu/common/aarch64/plat_helpers.S` にあります。

## 検索

`<leader>ff` ファイル、`fg` 全文、`fw` カーソル下の単語、`fb` 開いているファイル、`fr` 直前の検索の再表示、`fk` キー割り当て。

## AsciiDoc・Markdown

- `gd`: `include::`、`image::`、`xref:`、`<<id>>`、Markdown のリンクの参照先へ移動します。
- `<leader>ap`: AsciiDoc はブラウザでプレビュー、Markdown は画面内の装飾表示を切り替えます。
- 保存すると textlint が日本語を校正します。`~/.textlintrc.json` が無い場合だけ、`setup/textlintrc.json` をコピーします。

## AI（`<leader>a`）

| キー | 動作 |
|---|---|
| `<leader>aa` / `at` / `ai` / `as` | CodeCompanion: チャット / 開閉 / インライン編集 / 選択範囲をチャットへ |
| `<leader>ac` / `af` | Claude Code: 開閉 / フォーカス |
| `<leader>av`（選択中） / `ab` | Claude Code: 選択範囲を渡す / このファイルを渡す |
| `<leader>ay` / `an` | Claude Code: 変更案を採用 / 却下 |
| `<leader>aC` / `ar` | Claude Code: 直前の会話を継続 / 過去の会話を選ぶ |
| `<C-j>`（挿入モード） | Claude による補完（手動起動。API の従量課金） |

変更案は左右の差分で表示されます。右側をその場で手直ししてから `<leader>ay` で採用すると、手直しした内容が保存されます。

Claude Code の画面から編集画面へ戻るには、`<Esc>` を素早く2回押してから `<C-w>h` を押します。

tmux の別ペインで動かす場合は、同じプロジェクトで `claude` を起動し、`/ide` を実行すると Neovim に接続されます。複数の作業を並行して任せるときは、作業ごとに git worktree を分けます。

```bash
claude -w parser-fix --tmux   # 専用の worktree と tmux セッションを作って開始
claude agents                 # バックグラウンドの作業を一覧
```

MCP サーバーは Claude Code に直接登録します。

```bash
claude mcp add --scope user <名前> -- <起動コマンド> <引数>
claude mcp list
```

`install.sh` は、Claude Code にも同じ言語サーバーをプラグインとして登録します。編集直後の型エラーの検知と、シンボル単位の検索に使われます。不要なら `setup/install.sh --skip claude` で飛ばせます。

## うまく動かないとき

| 症状 | 確認すること |
|---|---|
| ジャンプできない | `:JumpInfo`、`:checkhealth vim.lsp` |
| Ruby で LSP が動かない | `Gemfile` があって `Gemfile.lock` が無いと ruby-lsp は起動しない。`bundle install` を実行する |
| rbenv に Ruby の版を追加した | `setup/install.sh --only ruby`（gem は版ごとに入るため、全ての版に ruby-lsp を入れる） |
| nvm の既定の版を変えた | `setup/install.sh --only node`（textlint などを入れ直す） |
| Python のパッケージに飛べない | `:JumpInfo` の「Python」が、そのプロジェクトの環境か確認する。`.venv`、`.python-version` の順に使う |
| 導入漏れ・版のずれの確認 | `setup/install.sh --check` |
