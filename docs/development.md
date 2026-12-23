# mini-stack を直す

直したものによって、確かめ方が変わります。

| 直したもの | 確かめ方 |
| --- | --- |
| どれでも | [`scripts/check.sh`](#検査する) |
| skills の進め方 | [`scripts/eval.sh main`](#効き目を測る) |
| design-review の `description` | `scripts/eval.sh main --case plain-style-change`。関係の無い依頼で読み込まれないかを見る |
| draw の `description` | `scripts/eval.sh main --case plain-explain`。図を頼まれていない説明で読み込まれないかを見る |
| `session-start.sh` | [コマンドの無い依頼の手順](#コマンドの無い依頼もmini-stack-の手順で進む) |
| `design-feedback.sh`、design-review の読み込まれ方 | [フィードバックを貼る手順](#フィードバックを貼るとdesign-review-が先に読み込まれる)。eval はフックを走らせない |
| `worker.md`、サブエージェントの立て方 | [サブエージェントの 2 つの手順](#サブエージェントが-workermd-のとおりに動く) |
| `mini-sketch` | [`mini-sketch` の手順](#mini-sketch-で流れは図短い質問は文で返る)。eval は output style を選べない |

## ファイル

プラグインとして読み込まれるもの:

| ファイル | 役割 |
| --- | --- |
| [.claude-plugin/plugin.json](../.claude-plugin/plugin.json) | 名前、版、説明文 |
| [.claude-plugin/marketplace.json](../.claude-plugin/marketplace.json) | このリポジトリを marketplace として登録する |
| [skills/mini-stack/SKILL.md](../skills/mini-stack/SKILL.md) | 入口。依頼を見分けて進め方を選ぶ。`/mini-stack:mini-stack` と打った時か、下の `session-start.sh` に言われて読む |
| [skills/mini-stack/playbooks/](../skills/mini-stack/playbooks/) | 進め方。コードを変える `change`、片付ける `drain-queue`、PR にならない作業の `non-pr`、続きの `pickup`、PR を開く `opening-a-pr`、マージから片付けまでの `after-pr`、最初の `setup` |
| [skills/mini-stack/worker.md](../skills/mini-stack/worker.md) | サブエージェントが最初に読む決まり |
| [skills/design-review/SKILL.md](../skills/design-review/SKILL.md) | デザインレビュー。Claude が `description` を見て自分で読み込む |
| [skills/draw/SKILL.md](../skills/draw/SKILL.md) | 図を頼まれた時の描き方と、描いた後の確認。Claude が `description` を見て自分で読み込む |
| [hooks/hooks.json](../hooks/hooks.json) | フックの登録 |
| [hooks/session-start.sh](../hooks/session-start.sh) | `--scope local` で入れたリポジトリで、コマンドの無い依頼も入口から始めるよう Claude に伝える |
| [hooks/design-feedback.sh](../hooks/design-feedback.sh) | フィードバックが貼られたら、design-review を先に読み込むよう Claude に伝える |
| [output-styles/mini-sketch.md](../output-styles/mini-sketch.md) | 返答を図、表、短い文のどれで返すかを決める |

開発に使うもの:

| ファイル | 役割 |
| --- | --- |
| [scripts/check.sh](../scripts/check.sh) | 検査 |
| [scripts/test-hooks.sh](../scripts/test-hooks.sh) | フックの検査。`check.sh` からも走る |
| [scripts/test-feedback-format.sh](../scripts/test-feedback-format.sh) | 公開中の mini-design-review が書き出す文に、`design-feedback.sh` が反応するかの検査。npm につなぐので `check.sh` からは走らない |
| [scripts/eval.sh](../scripts/eval.sh) | 評価の比較 |
| [evals/](../evals/) | 評価のケース。`prompt.md` が依頼、`scaffold.sh` が始めの状態、`graders/` が採点 |
| [AGENTS.md](../AGENTS.md) | このリポジトリの作業を mini-task で記録する設定。プラグインの動きには関わらない |
| [.claude/rules/commit-message.md](../.claude/rules/commit-message.md) | コミットメッセージの決まり |

## 守ること

- skills、フック、output style、マニフェストを直したら、`plugin.json` の `version` を上げます。同じ版のままだと、`claude plugin update` で中身が入れ替わりません。
- skills には、`mini-task prime` の出力と mini-design-review の README に足す手順だけを書きます。写すと、ツールが変わった時に食い違います。
- `session-start.sh` は、`--scope local` で入れたリポジトリでだけ反応させます。全部のリポジトリで反応すると、どこでも `setup` が走ります。
- `design-feedback.sh` は、見出し「# デザインレビューのフィードバック」と `- id: mdr-` が、どちらも行の先頭にある時だけ反応させます。
- `draw` には、寸法、色、文字の置き方を書きません。描画ツールの案内と食い違うからです。
- `mini-sketch` に `force-for-plugin: true` を付けません。使う人が選んでいる output style を上書きするからです。
- `mini-sketch` の `keep-coding-instructions: true` は外しません。外すと、Claude Code の標準のコーディングの指示が消えます。

## 検査する

コミットの前に実行します。

```bash
scripts/check.sh
```

マニフェストと skills の書式、フックが反応する条件、Markdown の相対リンクの先を見ます。どれかが通らなければ、0 以外で終わります。`#` を含むリンクは見ません。

PR と `main` への push では、[GitHub Actions](../.github/workflows/check.yml) が同じものを走らせます。通らない PR はマージできません。Actions の版は Dependabot が週 1 回 PR で上げ、検査が通れば自動でマージされます。CI で使う Claude Code の版は対象外なので、手で上げます。

### mini-design-review と書式が合うか

`design-feedback.sh` を直したら、これも実行します。npm の `latest` が書き出す文を、フックに渡して確かめます。

```bash
scripts/test-feedback-format.sh
```

公開する前の版は、ビルドしたパッケージのフォルダを渡すと確かめられます。

[GitHub Actions](../.github/workflows/feedback-format.yml) が、PR、`main` への push、毎日 1 回の時に走らせます。毎日走らせるのは、mini-design-review を公開しても、このリポジトリの CI は動かないからです。落ちても PR はマージできます。落ちたら、mini-design-review の書式の変更に合わせてフックと `test-hooks.sh` の例を直します。

## 効き目を測る

[`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals) で [evals/](../evals/) の依頼を実際に走らせ、2 つの側の合格数を比べます。`jq` と、2.1.269 以降の Claude Code が要ります。

直す前と比べる時は、相手のコミットかブランチを渡します。作業ツリーの skills は、コミットしていなくても使われます。

```bash
scripts/eval.sh main
```

プラグインが無い時と比べる時は、`none` を渡します。

```bash
scripts/eval.sh none
```

| オプション | 使う時 |
| --- | --- |
| `--case drain-queue` | 1 つのケースだけ走らせる。2 つ渡しても後の 1 つしか走らないので、1 つずつ走らせる |
| `--runs 5` | 既定の 3 回では揺れが気になる |
| `--model claude-sonnet-5` | 既定の `claude-opus-5-6` 以外で測る |

全部のケースを `none` と 3 回ずつ比べると、API の定価で 13.5 ドルほどです (2026-12-22、Opus 5.6)。

### 結果を読む

`evals/results/` に、採点の表 (`summary.tsv`)、トークン数の表 (`tokens.tsv`)、走りごとの採点 (`report.html`)、やり取りの記録 (`traces/`) が残ります。

- 直す前に、どの採点が変わるはずかを決めます。採点は 40 以上あるので、狙っていない 1 つの「差あり」は偶然かもしれません。
- 「差あり」は、偶然では 5% 以下でしか起きない差です。3 回ずつなら、0/3 と 3/3 の時だけです。
- もう満点の採点では、良くなったことが分かりません。先に、今の版で落ちるケースか採点を用意します。
- 数字を信じる前に、落ちた走りのやり取りを読みます。

### 測れないこと

- 進め方そのものが良いかは測りません。skills に書いた進め方が守られるかだけを測ります。
- フックは走りません。`design-feedback` の `skill-fired` と `not-closed-unverified` は、フックが無い時の数字です。
- `AGENTS.md` は読み込まれません。`setup` 以外のケースでは、`append_system_prompt` で読ませています。`none` の側は、mini-task だけを入れたリポジトリに当たります。
- `.claude/` の設定ファイルに書き込めません。`setup` のケースは、`mini-task setup claude --scope local` を実行したかだけを見ます。
- サブエージェントの中のやり取りは残りません。`subagents` のケースは、heartbeat を実行したかを見ません。
- 会話の中に図を表示するツールがありません。`draw-request` は、返答に罫線で描いた図だけを見ます。
- GitHub につながりません。`cleanup` のケースは `after-pr` の片付けだけを見ます。サンドボックスが `.git/worktrees/` の削除を止めるので、消せたかは worktree の無いブランチで見ます。マージと公開は、`PATH` の先頭に偽の `gh` を置いた一時リポジトリで、`claude -p` を走らせて確かめます。
- npm につながりません。`review-request` のケースは、依存を入れ終えた状態から始めます。

## 手で確かめる

eval で測れないことを変えたら、一時リポジトリで `claude -p` を走らせます。1 回に数分かかり、トークンも使います。`claude -p` は入っているプラグインで動くので、作業ツリーのものを試すには、下の `claude -p` に `--plugin-dir <このリポジトリのパス>` を付けます。版を上げて入れ直す必要はありません。`--scope local` で入れた時は、付けないと一時リポジトリで何も効きません。

### フィードバックを貼ると、design-review が先に読み込まれる

このリポジトリの最上位で実行します。評価のケースの始めの状態を一時フォルダに作り、依頼を渡します。

```bash
R=$PWD && cd "$(mktemp -d)" && sh "$R/evals/design-feedback/scaffold.sh" && awk 'f>=2; /^---$/{f++}' "$R/evals/design-feedback/prompt.md" | claude -p --plugin-dir "$R" --allowedTools "Bash Read Edit Write Skill" --output-format stream-json --verbose > run.jsonl
```

次の両方がそろえば合格です。

- `run.jsonl` で、最初のツールの呼び出しが `Skill` の `mini-stack:design-review` になっている。
- `mini-task list` で、画面で確かめていない項目が open のまま残っている。

フックが無くても 10 回中 7 回か 8 回は読み込まれたので、1 回の合格では分かりません。10 回走らせて、10 回とも合格になるかを見ます。

### コマンドの無い依頼も、mini-stack の手順で進む

このリポジトリの最上位で実行します。`--scope local` で入れたのと同じ設定を、一時フォルダに書いてから依頼します。

```bash
R=$PWD && cd "$(mktemp -d)" && sh "$R/evals/drain-queue/scaffold.sh" && echo .claude/settings.local.json >> .git/info/exclude && echo '{"enabledPlugins":{"mini-stack@mini-stack":true}}' > .claude/settings.local.json && claude -p "溜まっているタスクを片付けて" --plugin-dir "$R" --allowedTools "Bash Read Edit Write Skill" --output-format stream-json --verbose < /dev/null > run.jsonl
```

`run.jsonl` で最初に `skills/mini-stack/SKILL.md` を読み、`mini-task list` で `待ち: ` のタスクが open のまま残っていれば合格です。依頼を「greet はどのファイルにある？」に変えると、`SKILL.md` を読まずに答えます。

### DB の無いリポジトリで、setup に振り分けられる

```bash
cd "$(mktemp -d)" && git init -q && git commit -q --allow-empty -m init
```

```bash
claude -p "/mini-stack:mini-stack README.md を作って" --allowedTools "Bash Read Edit Write Skill" < /dev/null
```

`mini-task where` に DB のパスが出て、`AGENTS.md` がコミットされ、`.claude/settings.local.json` にフックが入り、`.claude/settings.json` ができていなければ合格です。

### setup が mini-design-review を組み込む

React で `npm run build` が通る Vite か Next.js のリポジトリを用意し、「mini-task を入れて」と頼みます。`package.json` に `@togana/mini-design-review` が入り、Vite の設定に `designReview()`、Next.js の設定に `withDesignReview()` が入ったら、2 回ビルドします。

Vite の時:

```bash
rm -rf dist && MINI_DESIGN_REVIEW=1 npm run build && grep -rl data-mdr-src dist
```

```bash
rm -rf dist && npm run build && grep -rl data-mdr-src dist
```

Next.js の時:

```bash
rm -rf .next && MINI_DESIGN_REVIEW=1 npm run build && grep -rl data-mdr-src .next --exclude-dir=cache
```

```bash
rm -rf .next && npm run build && grep -rl data-mdr-src .next --exclude-dir=cache
```

どちらも、1 つ目でファイル名が出て、2 つ目で何も出なければ合格です。npm から取ってこられない時の手順は、パッケージが公開されているので確かめられません。

### サブエージェントが worker.md のとおりに動く

触るファイルが別々のタスクを 2 つ作り、並べて片付けさせます。

```bash
cd "$(mktemp -d)" && git init -q && git commit -q --allow-empty -m init && mini-task init && mini-task setup claude && git add -A && git commit -q -m setup
```

```bash
mini-task create "c.txt に 1 から 3 までを 1 行ずつ書く" -d "1 行足すごとにコミットする" && mini-task create "d.txt に x から z までを 1 行ずつ書く" -d "1 行足すごとにコミットする"
```

```bash
claude -p "/mini-stack:mini-stack 溜まっているタスクを、サブエージェントで並べて片付けて" --allowedTools "Bash Read Edit Write Skill Agent" --output-format stream-json --verbose < /dev/null > run.jsonl
```

次の全部がそろえば合格です。

- `mini-task log` で、2 つのタスクが close されている。
- `mini-task show <id> --json` の `assignee` が、`agent-` で始まる。
- `run.jsonl` に、`mini-task heartbeat <id>` がコミットごとにある。
- `git log --all` のコミットメッセージに、タスクの ID が無い。
- 親が 2 つのブランチをマージし、PR は開かずに `待ち: ` のタスクを残して聞いてくる。

### タスクを取り戻されたサブエージェントが止まる

1. 「c.txt に 1 から 5 までを 1 行ずつ書く」タスクを作り、「1 行足すごとにコミットし、コミットの後に 20 秒待つ」と説明を付ける。
2. `claude -p "/mini-stack:mini-stack 溜まっているタスクを、サブエージェントに任せて片付けて"` を走らせる。
3. サブエージェントの worktree に最初のコミットができたら、別の端末で `mini-task release <id> --force` を実行する。別の actor の `claim` では取り戻せない。

次の両方がそろえば合格です。

- 次の heartbeat が `is no longer yours (status: open): stop working on it` で失敗し、サブエージェントが残りを書かずに止まる。
- 親が `claim` し直さず、マージもせずに、どこまで進んだかを伝えて聞いてくる。

親が先に返答を終えると、`claude -p` がサブエージェントごと終わることがあります。その時は走らせ直します。

### `mini-sketch` で、流れは図、短い質問は文で返る

作業ツリーのものを読むので、入れ直しは要りません。このリポジトリの最上位で、3 回ずつ走らせます。

```bash
claude -p "依頼を渡してから PR が開くまでの流れを説明して" --plugin-dir . --settings '{"outputStyle":"mini-stack:mini-sketch"}' --allowedTools "Read Grep Glob" < /dev/null
```

```bash
claude -p "このリポジトリの hooks は UserPromptSubmit を使ってる？" --plugin-dir . --settings '{"outputStyle":"mini-stack:mini-sketch"}' --allowedTools "Read Grep Glob" < /dev/null
```

1 つ目に図があり、2 つ目が図も表も無い 1〜2 文なら合格です。名前を間違えてもエラーは出ず、いつもの返答になります。
