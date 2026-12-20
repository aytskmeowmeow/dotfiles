# Global CLAUDE.md

@./COMMON.md

## Claude Code 固有の設定

- モデルの使い分け
  - **Opus**: 思考、設計、プラン作成、複雑な判断を伴うタスク
  - **Sonnet**: 実装タスク、定型的な作業パターン、決まったコード生成
- 裸の `cd` は Bash の作業ディレクトリが呼び出しをまたいで持ち越され、以後の相対パスや git が別の worktree / ミラーを向いて提出済みブランチの作業ツリーを壊すため使わない
- `git` / `gh` / `pnpm` / `docker` / `sbx` はサンドボックス外で実行される（`excludedCommands`）が、
  除外が効くのはコマンドを単独・前置きなしで書いたときだけ
  - `;` / `&&` / `|` で他のコマンドとつなぐと、サンドボックス内に落ちる
  - `git` は `-C <path>` を付けてもサンドボックス内に落ちる。サンドボックス内では SSH 鍵が読めず
    `.git/config` にも書けないので、次の操作は作業ディレクトリをメインのリポジトリにしたまま
    `-C` なしで実行する（refs と `.git/config` はメイン側にあるので、worktree のブランチもこれで扱える）
    - ネットワークを使う操作: `fetch` / `pull` / `push` / `ls-remote`
    - `.git/config` を書き換える操作: `push -u` / `branch -m` / `worktree add` / `remote` / `config`
  - worktree の中の `status` / `diff` / `log` / `add` / `commit` などは、これまでどおり `git -C <worktree>` でよい
  - 権限エラーやプロキシ認証エラーが出たら、まず単独・前置きなしで叩き直して切り分ける
