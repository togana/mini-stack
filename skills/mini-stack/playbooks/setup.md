### setup

mini-task を入れ、フロントエンドのリポジトリなら mini-design-review も入れる。

1. `mini-task init` を実行し、続けて `mini-task setup claude --scope local` を実行する。フックは元のチェックアウトの `.claude/settings.local.json` に入り、コミットしなくても、どの worktree でも効く。どちらも、もう入っている DB やフックは変えないので、DB がある時も実行する。何をするかは、mini-task の README の「使い始める」にある。
   - `flag provided but not defined: -scope` と出たら、mini-task が古い。`--scope local` を外して `.claude/settings.json` に入れることはせず、mini-task の更新を依頼者に頼んで、ここで止まる。
2. mini-design-review を入れるかを決める。入れるのは、JSX か TSX を書いていて、`package.json` の `vite` か `next` の版が、`npm view @togana/mini-design-review peerDependencies` に出る範囲に入るリポジトリだけ。`vite` も `next` も無ければ、このコマンドは実行しない。コマンドが失敗したら、3 の「インストールに失敗した時」と同じに扱う。ワークスペースでは、Vite か Next.js を使うパッケージの `package.json` を見る。版が `catalog:` なら、`pnpm-workspace.yaml` の `catalog` で版を見る。入れる先も、そのパッケージにする。ほかの場合は入れずに、理由を `mini-task decide` に残す。
3. 入れる場合は、npm のパッケージ `@togana/mini-design-review` を開発用の依存に足す。そのリポジトリのパッケージマネージャー (lockfile で分かる) を使う。続きは、入った `node_modules/@togana/mini-design-review/README.md` にある、使っているフレームワークの導入の手順に従う。有効にする条件は、README の既定 (`MINI_DESIGN_REVIEW=1` の時だけ) のままにする。本番のビルドには入れない。
   - 入れる前に、リポジトリの README、`CLAUDE.md`、`AGENTS.md` から、依存と版の決まりを探して読む。入れた後は `git diff` を見て、パッケージマネージャーが `package.json` と lockfile のほかに書き足したもの (公開日の例外など) が無いかを確かめる。
   - インストールに失敗した時 (npm に無い、取ってこられないなど) と、入った依存や書き足されたものがリポジトリの決まりに合わない時は、ここで止まらない。この手順で変えたものを全部戻す。決まりの例外を足すかどうかは、エージェントが決めずに依頼者に聞く。失敗したコマンドとエラー、または合わない決まりを `mini-task decide` に残す。`待ち: mini-design-review を入れる` のタスクを作って open のまま残し、いつ入れられるかと、再開する時の手順を書く。4 に進む。
4. 確かめる。
   - `mini-task where` に DB のパスが出て、`not created yet` が出ない。
   - [SKILL.md](../SKILL.md) の「最初に」の `grep` が、`.claude/settings.local.json` を出す。ほかにどのフックが入るかは、mini-task の README にある。
   - mini-design-review を入れた場合だけ、`MINI_DESIGN_REVIEW=1` を付けてビルドした出力に `data-mdr-src` があり、付けずにビルドした出力には無い。
5. `AGENTS.md` と、mini-design-review のために変えたファイルをコミットする。`.claude/settings.local.json` は個人の設定なので、コミットしない。
6. [opening-a-pr](opening-a-pr.md) を通る。

**報告:** 入れたもの、入れなかったものと入れられなかったもの、それぞれの理由、確かめた結果。
