### after-pr

PR を開いた後の作業。マージ、公開、手元の更新、片付けを扱う。

頼まれた段だけを進める。「マージして」なら 3 で終え、公開と片付けはしない。頼まれていない段は、残っていることを報告に書く。PR を開いた時や CI が通った時に、頼まれずにマージしない。

1. 頼まれた段を、まとめて 1 つのタスクにして `claim` する。公開を頼まれたら、リポジトリの README、開発の手順、`.github/workflows` から、公開の決まりを先に読む。
2. マージする前に確かめる。どれかに当たれば、マージせずに直すか聞く。
   - `gh pr checks <番号>` が通っていない。まだ走っているなら、終わるまで待つ。落ちたら原因を直し、[change](change.md) の確かめから通し直す。check が 1 つも無いリポジトリでは、手元でテストを通す。
   - `gh pr view <番号> --json headRefOid` が、確かめたコミットと違う。ほかの誰かが push している。
   - マージすると公開まで走る PR (リリース PR など) なのに、公開もその PR のマージも、名指しで頼まれていない。
3. `gh pr merge <番号> --match-head-commit <SHA>` でマージする。マージの種類 (`--merge`、`--squash`、`--rebase`) は、そのリポジトリの最近の PR に合わせる。`--admin` は使わない。`--delete-branch` も付けない。worktree の中では失敗し、片付けは 6 で確かめてから行うからだ。終わったら `gh pr view <番号> --json state` が `MERGED` なのを見る。
4. 公開する。1 で読んだ決まりに従う。出す前に、版と、入る変更を見る。頼まれた版と違えば聞く。終わったら、配る先 (npm、GitHub のリリースなど) に新しい版が出たことを見る。失敗しても、push したタグを消したり付け直したりしない。
5. 手元を更新する。
   - 元のチェックアウトは、既定のブランチにいて変更が無い時だけ、`git -C <元のチェックアウト> pull --ff-only` で進める。違う時は、触らずに伝える。
   - 公開したものを手元で使っているなら、その README の更新の手順で上げ、版を見る。
6. 片付ける。名指しされたものだけ、名指しが無ければマージした PR のブランチと worktree だけを消す。先に `git fetch --prune` し、1 つずつ次を確かめる。どれかに当たれば、消さずに残し、理由を伝えて聞く。
   - マージされていない。`git merge-base --is-ancestor <ブランチ> origin/<既定のブランチ>` で見る。squash や rebase でマージしたものは外れるので、`gh pr list --head <ブランチ> --state merged --json number,headRefOid` の `headRefOid` がブランチの先端と同じかで見る。
   - worktree に、コミットしていないファイルがある。`git -C <worktree> status --porcelain --ignored` で見る。`git worktree remove` は、`.env` や手元の DB のような git が無視するファイルを、何も言わずに消す。作り直せるもの (`node_modules`、ビルドの出力) だけなら消してよい。
   - `mini-task list --status in_progress` に、その worktree のフォルダ名を `@担当` に持つタスクがある。ほかのエージェントが使っている。
   - 自分がいま動いている worktree である。

   消す時は、`git worktree remove <worktree>`、`git branch -d <ブランチ>` の順にする。`git worktree remove` に `--force` を付けない。`git branch -D` は、上の `headRefOid` で確かめたものだけに使う。GitHub にブランチが残っていれば、`git push origin --delete <ブランチ>` で消す。
7. タスクを `close` する。`--reason` には、マージした PR、公開した版、消したブランチの名前と先端の SHA を書く。SHA があれば、後で戻せる。このマージや公開を待っていた `待ち: ` のタスクがあれば、確かめてから閉じる。

**報告:** マージした PR、公開した版と見た場所、更新したもの、消したもの、残したものとその理由。
