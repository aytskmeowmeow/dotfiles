# Claude Code ステータスライン

Claude Code のフッター（ステータスライン）に、作業ディレクトリ・git の状態・モデル名・context 使用率を表示するスクリプトです。

表示例:

```
 /dotfiles/.claude/statusline  main [!2?1] Opus ctx:42%
```

| 要素 | 色 | 内容 |
|---|---|---|
| ディレクトリ | 青 | カレントディレクトリ。ホームは `~` に置き換え、4 階層以上は末尾 3 階層だけ表示 |
| ブランチ | シアン | git のブランチ名（detached HEAD なら短いコミットハッシュ） |
| git 状態 | 黄 | `!N` = 変更ありのファイル数、`?N` = 未追跡ファイル数。どちらも 0 なら非表示 |
| モデル | 緑 | `model.display_name` |
| context | マゼンタ | `context_window.used_percentage` を四捨五入した値 |

## ファイル構成

| パス | 役割 |
|---|---|
| `~/dotfiles/.claude/statusline/statusline-command.sh` | 本体（git 管理） |
| `~/.claude/statusline-command.sh` | 本体へのシンボリックリンク。Claude Code はこのパスを実行する |
| `~/.claude/settings.json` の `statusLine` キー | スクリプトを呼び出す設定。**dotfiles では管理しない**（理由は後述） |

## セットアップ（新しいマシン）

1. 依存コマンドを入れる: `jq` と `git`（`git` は Brewfile に入っているが、`jq` は入っていないので別途インストールする）
2. `~/dotfiles/install.sh` を実行する。`~/.claude/statusline-command.sh` へのシンボリックリンクが張られる
3. `~/.claude/settings.json` のトップレベルに次のキーを追加する（既にあれば不要）:

   ```json
   "statusLine": {
     "type": "command",
     "command": "bash ~/.claude/statusline-command.sh"
   }
   ```

4. Claude Code を再起動し、フッターに表示されることを確認する

`install.sh` は `settings.json` を書き換えません。手順 3 は手で行ってください。

### 手でリンクだけ張る場合

```sh
mkdir -p ~/.claude
ln -snfv ~/dotfiles/.claude/statusline/statusline-command.sh ~/.claude/statusline-command.sh
```

## 動作確認

Claude Code を起動せずに、ダミーの JSON を渡して出力を確認できます。

```sh
echo '{"workspace":{"current_dir":"'"$HOME"'/dotfiles"},"model":{"display_name":"Opus"},"context_window":{"used_percentage":42.4}}' \
  | bash ~/.claude/statusline-command.sh; echo
```

## 仕組み

- Claude Code は、セッションの状態を JSON にしてスクリプトの標準入力に渡し、標準出力の 1 行目をフッターに表示する
- 使っている入力フィールド: `workspace.current_dir`（無ければ `cwd`）、`model.display_name`、`context_window.used_percentage`
- 値が無いフィールドは、その要素ごと表示しない
- git の情報は `--no-optional-locks` 付きで読み、作業中のリポジトリのロックと競合しないようにしている

## 編集するとき

- 編集するのは `~/dotfiles/.claude/statusline/statusline-command.sh`（リンク先の本体）。保存すれば次の再描画から反映される
- 表示項目を足すときは、Claude Code が渡す JSON のフィールド名を公式ドキュメント（Claude Code の "Status line" のページ）で確認する

## settings.json を dotfiles で管理しない理由

`~/.claude/settings.json` には、勤め先の内部情報（`autoMode.environment` の組織・private repo の構成、社内 plugin の marketplace など）が入っています。dotfiles は public リポジトリなので、この README の手順どおり、各マシンでそれぞれ `statusLine` キーを追加してください。
