---
name: mini-stack
description: mini-task と mini-design-review で開発を進める入口。依頼を見分けてプレイブックに振り分ける。/mini-stack で使う。
disable-model-invocation: true
---

# mini-stack

依頼を 1 つのプレイブックに振り分けて、その手順で進める。
タスクの切り方、`claim`、`decide`、`close` の基本は `mini-task prime` が出す手順にある。このスキルは、その手順に足すことだけを書く。

## 最初に

1. 次の 2 つを実行する。`not created yet` と出た時と、`grep` がファイル名を 1 つも出さない時 (フックが無い) は、依頼が何であっても先に [setup](playbooks/setup.md) を進める。終わったら元の依頼に戻る。

   ```bash
   mini-task where
   grep -ls 'mini-task prime --hook' .claude/settings.json .claude/settings.local.json ~/.claude/settings.json "$(git rev-parse --path-format=absolute --git-common-dir)/../.claude/settings.local.json"
   ```

   最後のパスは元のチェックアウトの設定で、どの worktree でも効く。worktree の中だけを見て、フックが無いと決めない。
2. `mini-task prime` の出力がこのセッションに無ければ、実行して読む。
3. 下の表から、依頼に合うプレイブックを 1 つ選ぶ。
4. 選んだプレイブックの手順を、タスクリストに一字一句そのまま写してから始める。

| 依頼 | 進め方 |
| --- | --- |
| mini-task や mini-design-review をこのリポジトリに入れる | [setup](playbooks/setup.md) |
| 機能追加、バグ修正、リファクタリングなど、コードを変える | [change](playbooks/change.md) |
| 溜まっているタスクを片付ける | [drain-queue](playbooks/drain-queue.md) |
| 調べるだけ、設定を変える、やらないと決める | [non-pr](playbooks/non-pr.md) |
| 前回の続き、ほかのエージェントの作業の引き継ぎ | [pickup](playbooks/pickup.md) |
| PR を開く | [opening-a-pr](playbooks/opening-a-pr.md) |
| PR をマージする、公開する、手元を更新する、終わったブランチと worktree を消す | [after-pr](playbooks/after-pr.md) |
| 「# デザインレビューのフィードバック」で始まる文章が貼られた。デザインレビューを頼む | [design-review スキル](../design-review/SKILL.md) |
| 図で見せる、図に描く | [draw スキル](../draw/SKILL.md)。図を見せるだけなら、タスクは作らない |
| 何をしたかの報告、日報 | プレイブックは使わない。`mini-task report --markdown` の出力を見せる。期間は `--since 7d` のように指定する |

after-pr のほかは、どのプレイブックも最後に [opening-a-pr](playbooks/opening-a-pr.md) を通る。

## 共通の決まり

- `close` の `--reason` には、何をしたか、なぜそうしたか、選ばなかった案を書く。
- 待っていることと、後で確かめることは、`close` せずに open のタスクで残す。タイトルは `待ち: ` で始める。
- PR にならない作業もタスクにする。[non-pr](playbooks/non-pr.md) で扱う。

## サブエージェント

タスクを並べて進める時だけ使う。

- Agent ツールには必ず `isolation: "worktree"` を付ける。mini-task の actor は worktree のフォルダ名で決まる。同じチェックアウトで動かすと親と同じ actor になり、claim の持ち主のチェックが効かなくなる。`--actor` と `MINI_TASK_ACTOR` は使わない。
- worktree はいまの HEAD から作られる。渡すタスクに要る変更は、先にコミットしておく。
- 親がタスクを `create` し、サブエージェントに `claim` させる。同じファイルを触るタスクは、同時に渡さない。
- 指示の 1 行目は `<このファイルのあるフォルダの絶対パス>/worker.md を読んでから始める。` にする。続けて、タスクの ID とゴールだけを書く。
- 返ってきたら、親がそのブランチの差分を読み、自分のブランチにマージする。PR は親が開く。
- heartbeat が失敗して止まったと返ってきたら、そのタスクは誰かが意図して取り戻したものだ。親が `claim` し直さず、サブエージェントにも取り直させない。止まるまでのブランチはマージせず、ブランチ名と、どこまで進んだかを依頼者に伝えて、どうするかを聞く。

## 報告

使ったプレイブック、`close` したタスク、open のまま残したタスクとその理由を書く。
