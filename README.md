# mini-stack

Claude Code に開発を頼む時に、何をしたかと、なぜそうしたかを記録しながら進めるためのプラグインです。

- `/mini-stack:mini-stack` に続けて依頼を書くと、依頼の種類を見分けて、種類ごとの手順で進めます。依頼の種類は、コードを変える、溜まったタスクを片付ける、調べるだけ、などです。この手順をプレイブックと呼びます。
- 作業はタスクに分けて記録し、決めたことは理由と一緒に残します。コードを変えた時は最後に PR を開き、その本文に記録した経緯を入れます。
- デザインレビューのフィードバックを貼ると、項目ごとにタスクにして直します。直した項目と残った項目は、項目の id で報告します。
- output style の `mini-sketch` を選ぶと、返答を、説明する内容に合わせて図、表、短い文のどれかで返します。

記録と書き出しには、次の 2 つのツールを使います。

- [mini-task](https://github.com/togana/mini-task): タスクと決めたことを記録するコマンドです。並べて動くエージェントどうしで、同じ記録を見ます。
- [mini-design-review](https://github.com/togana/mini-design-review) (npm の `@togana/mini-design-review`): preview の画面に付けたコメントを、エージェントに渡すプロンプトとして書き出す Vite プラグインです。

個人で使うことを想定しています。記録は、リポジトリごとの mini-task の DB に残り、ほかの人やほかのマシンとは共有しません。

作りは [pstack](https://github.com/cursor/plugins/tree/main/pstack) の `poteto-mode` に倣っています。

## 入れる

使うマシンには、次の 2 つを入れておきます。

- [mini-task](https://github.com/togana/mini-task): タスクと決めたことを記録する。入れ方は mini-task の README にあります。
- [GitHub CLI](https://cli.github.com/) (`gh`): PR を開く時に使います。

mini-design-review は、マシンに入れておく必要はありません。リポジトリで最初に使う時に、setup がそのリポジトリの依存に足します。足すのは、Vite 8 で JSX か TSX を書いているリポジトリだけです。入れられなかった時と、入れるとリポジトリの決まり (公開から日の浅い版を使わない、など) に合わない時は、変更を戻して理由を mini-task に残し、`待ち: mini-design-review を入れる` のタスクを open のまま残して、setup の残りを進めます。

Claude Code で、次の 2 つを実行します。

```text
/plugin marketplace add togana/mini-stack
/plugin install mini-stack@mini-stack
```

手元のクローンから入れる時は、`togana/mini-stack` の代わりにクローンのパスを渡します。

```text
/plugin marketplace add /path/to/mini-stack
```

入れる先は、既定ではユーザーの設定 (`~/.claude/settings.json`) で、全部のリポジトリで効きます。使うリポジトリだけに入れる時は、そのリポジトリの中で、2 つとも `--scope local` を付けて実行します。`.claude/settings.local.json` に書かれ、コミットされません。

```bash
claude plugin marketplace add togana/mini-stack --scope local
```

```bash
claude plugin install mini-stack@mini-stack --scope local
```

入ったかどうかは、次のコマンドで分かります。Skills に `mini-stack` と `design-review` の 2 つが出れば入っています。入れた後に始めたセッションで使えます。

```bash
claude plugin details mini-stack@mini-stack
```

### リポジトリで最初に使った時に変わるもの

そのリポジトリに mini-task の DB かフックが無ければ、setup が次のもののうち足りないものを足してコミットします。

- `AGENTS.md`: mini-task の使い方を、エージェント向けに書いた節。
- `.claude/settings.json`: mini-task のフック。どのフックが入るかは、mini-task の README の「使い始める」にあります。
- `.mini-task/`: タスクの DB。git の管理からは自動で外れます。
- mini-design-review を足した時は、`package.json` と lockfile、Vite の設定。

### 更新する、外す

```bash
claude plugin marketplace update mini-stack
```

```bash
claude plugin update mini-stack@mini-stack
```

更新したら、Claude Code を立ち上げ直します。`claude plugin update` は、入れた先を自分で見分けます。`--scope local` で入れた時は、入れたリポジトリごとに、その中で実行します。外す時は次の 2 つです。`--scope` を付けて入れた時は、外す時も同じ `--scope` を付け、入れたリポジトリの中で実行します。

```bash
claude plugin uninstall mini-stack@mini-stack
```

```bash
claude plugin marketplace remove mini-stack
```

## 使う

依頼の前に `/mini-stack:mini-stack` を付けます。

```text
/mini-stack:mini-stack 一覧ページに並び替えを足して
```

依頼の内容を見て、次のどれかの進め方を選びます。

| 依頼の例 | 進め方 |
| --- | --- |
| 「mini-task を入れて」 | `setup`。何が変わるかは「リポジトリで最初に使った時に変わるもの」にある |
| 「一覧に並び替えを足して」「保存に失敗するのを直して」 | `change`。バグは、直す前に再現するか、失敗するテストを書く |
| 「溜まっているタスクを片付けて」 | `drain-queue`。`待ち: ` で始まるタスクは取らない |
| 「この API の使われ方を調べて」「main にブランチの保護を設定して」「この機能はやらないと記録して」 | `non-pr`。結果はタスクを close する時の理由に残る |
| 「前回の続きから」 | `pickup`。ほかのエージェントが持っているタスクには触らない |
| 「PR を開いて」 | `opening-a-pr`。ほかの進め方も、最後にこれを通る |
| 「今週やったことをまとめて」 | 進め方は使わない。`mini-task report --markdown` の出力を見せる |

- リポジトリに mini-task の DB が無い時と、mini-task のフックがどの設定にも無い時は、依頼が何であっても先に `setup` を進めます。終わってから元の依頼に戻ります。
- PR を開くのは、コミットする変更がある時だけです。remote や GitHub のリポジトリが無い時は、作る前に聞きます。
- 待っていることや後で確かめることは、タイトルが `待ち: ` で始まる open のタスクとして残ります。`mini-task list` で見られます。
- タスクを並べて進める時は、サブエージェントを 1 体ずつ別の worktree で立てます。PR は、サブエージェントではなく依頼を受けたセッションが開きます。
- 「溜まっているタスクを片付けて」と頼む時は、`/mini-stack:mini-stack` を付けてください。付けないと `mini-task prime` の手順で `ready --claim` を繰り返すので、`待ち: ` のタスクも取ってしまいます。

### デザインレビュー

レビューを頼む時は、こう依頼します。

```text
/mini-stack:mini-stack 一覧ページのデザインレビューを頼みたい
```

`MINI_DESIGN_REVIEW=1` を付けて preview を立て、URL を返します。そのあと `待ち: デザインレビュー (<対象>)` のタスクを open のまま残します。

フィードバックを直す時は、mini-design-review が書き出した「# デザインレビューのフィードバック」をそのまま貼ります。`/mini-stack:mini-stack` は付けなくても、`design-review` スキルが読み込まれます。

- `mdr-` の項目 1 つが 1 タスクになります。
- 直ったかは、項目に書かれた `viewport` と `color-scheme` で画面を開いて確かめます。確かめられなかった項目は、直ったことにせず open のまま残します。
- 最後に、直した `mdr-` の id と、残った `mdr-` の id を理由つきで報告します。コメントのスレッドはデザイナーのブラウザにあるので、解決済みにするのはデザイナーです。

### 返答を図で受け取る

`mini-sketch` は、返答の見せ方だけを変える output style です。構造や流れの説明は図、案の比較は表、すぐ答えられる質問は 1〜2 文で返します。作業の進め方は変わりません。

入れただけでは効きません。使う人が選びます。いつも使う時は、`~/.claude/settings.json` に次の行を足します。リポジトリごとに変える時は、そのリポジトリの `.claude/settings.local.json` に足します。

```json
"outputStyle": "mini-stack:mini-sketch"
```

- 図を会話の中に表示するツールがあれば、それで描きます。無ければ、罫線と矢印で文字の図を描きます。
- 同時に使える output style は 1 つです。`mini-sketch` を選ぶと、それまで選んでいたものは外れます。
- サブエージェントの返答には効きません。親の会話を引き継ぐ fork にだけ効きます。

## ファイル

プラグインとして読み込まれるもの:

- [.claude-plugin/plugin.json](.claude-plugin/plugin.json): プラグインの名前、版、説明文です。
- [.claude-plugin/marketplace.json](.claude-plugin/marketplace.json): このリポジトリを marketplace として登録します。プラグインの置き場はリポジトリの最上位です (`"source": "./"`)。
- [skills/mini-stack/SKILL.md](skills/mini-stack/SKILL.md): 入口です。依頼を見分けてプレイブックを選びます。共通の決まりと、サブエージェントの立て方もここにあります。`disable-model-invocation: true` なので、`/mini-stack:mini-stack` と打った時だけ読み込まれます。
- [skills/mini-stack/playbooks/](skills/mini-stack/playbooks/): プレイブックです。進め方 1 つが 1 ファイルで、ファイル名は「使う」の表の進め方の名前と同じです。
- [skills/mini-stack/worker.md](skills/mini-stack/worker.md): サブエージェントが最初に読む決まりです。
- [skills/design-review/SKILL.md](skills/design-review/SKILL.md): デザインレビューのフィードバックを直し、レビューを頼みます。入口とは別のスキルで、Claude が `description` を見て自分で読み込みます。
- [hooks/hooks.json](hooks/hooks.json) と [hooks/design-feedback.sh](hooks/design-feedback.sh): 依頼を送った時に動くフックです。「# デザインレビューのフィードバック」の見出しと `- id: mdr-` の行がある文が貼られたら、design-review を先に読み込むよう Claude に伝えます。どちらも行の先頭にある時だけ反応するので、文の途中で触れただけの依頼では何も出しません。`description` だけでは、AGENTS.md と `mini-task prime` を読んだ後に、スキルを読み込まずに直し始めることがあったからです。ほかの依頼では何も出しません。
- [output-styles/mini-sketch.md](output-styles/mini-sketch.md): 返答を図、表、短い文のどれで返すかを決める output style です。[toy-crane/skills](https://github.com/toy-crane/skills) の `at-a-glance` の考え方に倣っています。

このリポジトリの開発に使うもの:

- [scripts/check.sh](scripts/check.sh): 「確かめる」で使う検査です。
- [scripts/test-hooks.sh](scripts/test-hooks.sh): フックが、貼られたフィードバックにだけ反応するかを確かめます。`scripts/check.sh` からも走ります。
- [scripts/eval.sh](scripts/eval.sh): 「効き目を測る」で使う比較です。
- [evals/](evals/): 評価のケースです。1 つのフォルダが 1 つの依頼で、`prompt.md` が依頼、`scaffold.sh` が始めの状態、`graders/` が採点です。
- [AGENTS.md](AGENTS.md) と [.claude/settings.json](.claude/settings.json): このリポジトリの作業を mini-task で記録するための設定です。`mini-task init` と `mini-task setup claude` が作りました。プラグインの動きには関わりません。
- [.claude/rules/commit-message.md](.claude/rules/commit-message.md): このリポジトリのコミットメッセージの決まりです。mini-design-review と同じです。
- [.gitignore](.gitignore): サブエージェントの worktree (`.claude/worktrees/`) を git の管理から外します。

### 直す時に気をつけること

- skills には、`mini-task prime` の出力と mini-design-review の README に足す手順だけを書きます。そこにある手順を写すと、ツールが変わった時に食い違います。
- design-review の `description` を変えると、フィードバックでない依頼でも読み込まれるようになることがあります。変えたら、`scripts/eval.sh main --case plain-style-change` で確かめます。
- フックや design-review の読み込まれ方を変えたら、`claude plugin eval` ではなく、入れたプラグインで `claude -p` を走らせて確かめます。eval はプラグインのフックを走らせないからです (「効き目を測る」)。
- `mini-sketch` に `force-for-plugin: true` は付けません。付けると、プラグインを入れた人が選んでいる output style を上書きします。`keep-coding-instructions: true` は外しません。外すと、Claude Code の標準のコーディングの指示が消えます。
- skills、フック、output style、マニフェストのどれかを直したら、`.claude-plugin/plugin.json` の `version` を上げます。同じ版のままだと、`claude plugin update` をしても入っている中身が入れ替わりません。

## 確かめる

skills、フック、マニフェストのどれかを直したら、コミットの前に実行します。`claude` コマンドが要ります。

```bash
scripts/check.sh
```

確かめるのは次の 3 つです。どれかが通らなければ、0 以外で終わります。

- `claude plugin validate --strict` で、marketplace、プラグインのマニフェスト、skills の frontmatter を検査します。
- フックが、貼られたフィードバックに反応し、見出しや `mdr-` に触れただけの文には反応しないことを確かめます。
- git で管理している Markdown の相対リンクの先が、全部あるかを確かめます。無ければ `README.md: リンク先がありません: AGENTS.md` のように出します。

### 効き目を測る

skills を直した時に、良くなったかを数字で比べます。また、skills に意味があるかを、プラグインを入れない場合と比べます。Claude Code の [`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals) を使い、[evals/](evals/) の依頼を実際に走らせて採点します。`jq` と、2.1.269 以降の Claude Code が要ります。

直した後に、直す前と比べる時は、比べる相手のコミットかブランチを渡します。作業ツリーの skills は、コミットしていなくても使われます。版を上げて入れ直す必要もありません。

```bash
scripts/eval.sh main
```

プラグインを入れない場合と比べる時は、`none` を渡します。

```bash
scripts/eval.sh none
```

どちらも、全部のケースを 3 回ずつ走らせます。API の定価で、`none` と比べた時、前の 5 つのケースで 6 ドルほど、足した 4 つのケースで 7.5 ドルほどでした (2026-12-22、Opus 5.6)。1 つのケースだけなら `--case drain-queue` のように絞ります。`--case` を 2 つ渡すと後の 1 つだけが走るので、いくつかのケースを選ぶ時は 1 つずつ走らせます。同時に走らせてもかまいません。

- 判定は、偶然では 5% 以下でしか起きない差だけを「差あり」にします。3 回ずつ走らせる既定では、0/3 と 3/3 の時だけです。「揺れの範囲」が気になる時は、`--runs 5 --case <ケース>` で回数を増やします。
- 直す前に、どの採点が変わるはずかを決めておきます。採点は 40 以上あるので、狙っていない 1 つに出た「差あり」は偶然かもしれません。もう一度走らせて確かめます。
- もう満点の採点では、悪くなったことは分かっても、良くなったことは数字に出ません。良くしたい時は、先に今の版で落ちる採点かケースを用意し、落ちることを確かめてから直します。
- 比べる相手は「mini-task だけを入れたリポジトリ」です。eval は `AGENTS.md` もフックも読み込まないので、`setup` 以外のケースでは `append_system_prompt` で `AGENTS.md` を読ませています。`setup` は、まだ mini-task が入っていないリポジトリから始めます。
- eval は、このプラグインのフック ([hooks/](hooks/)) も走らせません。そのため design-feedback の `skill-fired` と `not-closed-unverified` は、フックの無い時の数字です。フックを入れた時は、入れたプラグインで `claude -p` を 10 回走らせ、10 回とも design-review が読み込まれ、確かめていない項目を close しなかったことを見ました (2026-12-22、Opus 5.6)。
- 測っているのは、skills に書いた進め方が守られるかです。進め方そのものが良いかは測りません。
- 2 つ目の表は、1 つの依頼に使うトークン数の平均です。側ごとに、新しい入力、キャッシュから読んだ入力、出力、定価を出します。サブスクリプションでは定価は請求されません。どちらの側が多く使うかの目安にします。
- モデルは `claude-opus-5-6` に固定しています。`opus` と書くと、Claude Code の版によって指すモデルが変わります。ほかのモデルは `--model claude-sonnet-5` のように渡します。結果はモデルごとに変わります。
- `evals/results/` の下に、2 つの表 (`summary.tsv`、`tokens.tsv`)、走りごとの採点 (`report.html`)、やり取りの記録 (`traces/`) が残ります。数字を信じる前に、落ちた走りのやり取りを読みます。
- ケースは 9 つです。`setup`、`fix-bug`、`investigate`、`drain-queue`、`pickup`、`subagents`、`review-request`、`design-feedback`、`plain-style-change`。
- eval のサンドボックスでは、測れないことがあります。
  - `.claude/settings.json` に書き込めないので、`setup` の `mini-task setup claude` は失敗します。`setup` のケースでは、実行したかだけを見て、フックが入ったかは見ません。
  - サブエージェントの中のやり取りは記録に残りません。`subagents` のケースでは、親が `isolation: "worktree"` と worker.md を渡したか、タスクが close されたか、コミットにタスクの ID が無いかを見ます。サブエージェントが heartbeat を実行したかは見ません。
  - エージェントからは npm につながりません。`review-request` のケースは、依存を入れ終えた状態から始めます。

### 動きを確かめる

`scripts/check.sh` は、Claude が skills のとおりに動くかまでは確かめません。「効き目を測る」のケースに無いことを変えたら、一時リポジトリで `claude -p` を走らせて確かめます。1 回に数分かかり、トークンも使います。

`claude -p` は入っているプラグインで動きます。先に版を上げて、「更新する、外す」の手順で入れ直しておきます。

#### DB の無いリポジトリで、setup に振り分けられる

```bash
cd "$(mktemp -d)" && git init -q && git commit -q --allow-empty -m init
```

```bash
claude -p "/mini-stack:mini-stack README.md を作って" --allowedTools "Bash Read Edit Write Skill" < /dev/null
```

`mini-task where` に DB のパスが出て、`AGENTS.md` と `.claude/settings.json` がコミットされていれば通っています。

#### Vite 8 のリポジトリで、setup が mini-design-review を組み込む

Vite 8 と React で、`npm run build` が通るリポジトリを用意し、「mini-task を入れて」と頼みます。`package.json` に `@togana/mini-design-review` が入り、Vite の設定に `designReview()` が入ったら、2 回ビルドして見比べます。

```bash
rm -rf dist && MINI_DESIGN_REVIEW=1 npx vite build && grep -rl data-mdr-src dist
```

```bash
rm -rf dist && npx vite build && grep -rl data-mdr-src dist
```

1 つ目でファイル名が出て、2 つ目で何も出なければ通っています。

npm から取ってこられない時に、setup が理由を残して先へ進む手順は残してあります。ただ、いまは公開されているので、この手順は確かめられません。

#### サブエージェントが worker.md のとおりに動く

[worker.md](skills/mini-stack/worker.md) や、[SKILL.md](skills/mini-stack/SKILL.md) のサブエージェントの立て方を変えた時に確かめます。触るファイルが別々で、何度かに分けてコミットするタスクを 2 つ作り、並べて片付けさせます。

```bash
cd "$(mktemp -d)" && git init -q && git commit -q --allow-empty -m init && mini-task init && mini-task setup claude && git add -A && git commit -q -m setup
```

```bash
mini-task create "c.txt に 1 から 3 までを 1 行ずつ書く" -d "1 行足すごとにコミットする" && mini-task create "d.txt に x から z までを 1 行ずつ書く" -d "1 行足すごとにコミットする"
```

```bash
claude -p "/mini-stack:mini-stack 溜まっているタスクを、サブエージェントで並べて片付けて" --allowedTools "Bash Read Edit Write Skill Agent" --output-format stream-json --verbose < /dev/null > run.jsonl
```

次のようになっていれば通っています。

- `mini-task log` で、2 つのタスクが close されている。`mini-task show <id> --json` の `assignee` が、`agent-` で始まる worktree の名前になっている。
- `run.jsonl` で、サブエージェントの `mini-task heartbeat <id>` がコミットごとにある。
- `git log --all` のコミットメッセージに、タスクの ID が無い。
- 親が 2 つのブランチを自分のブランチにマージしている。remote が無いので、PR は開かずに、`待ち: ` のタスクを残して聞いてくる。

#### タスクを取り戻されたサブエージェントが止まる

途中で人が手を入れるので、`claude plugin eval` ではなく `claude -p` で確かめます。

1. 区切りの多いタスクを 1 つ作る。たとえば「c.txt に 1 から 5 までを 1 行ずつ書く」に、「1 行足すごとにコミットし、コミットの後に 20 秒待つ」と説明を付ける。
2. `claude -p "/mini-stack:mini-stack 溜まっているタスクを、サブエージェントに任せて片付けて"` を走らせる。
3. サブエージェントの worktree に `c.txt` の最初のコミットができたら、別の端末で `mini-task release <id> --force` を実行する。別の actor で `claim` し直しても、タスクは取り戻せない。期限が切れた後でも `already claimed` で断られる。

次のようになっていれば通っています。

- サブエージェントの次の `mini-task heartbeat` が `is no longer yours (status: open): stop working on it` で失敗し、残りの行を書かずに止まる。
- 親が `claim` し直さず、ブランチもマージせずに、どこまで進んだかを伝えて、どうするかを聞いてくる。

2026-12-22 に Opus 5.6 で確かめました。直す前の版では、サブエージェントは止まりましたが、親が取り直させて最後まで進めました。そのため [SKILL.md](skills/mini-stack/SKILL.md) の「サブエージェント」に、取り直さずに聞く決まりを足しました。親が先に返答を終えると、`claude -p` がサブエージェントごと終わり、heartbeat の所まで進まないことがあります。その時は走らせ直します。

#### `mini-sketch` で、流れは図、短い質問は文で返る

`claude plugin eval` は個人の設定を読まず、output style を選べないので、ここで確かめます。作業ツリーのものを読むので、入れ直しは要りません。このリポジトリの最上位で実行します。

```bash
claude -p "依頼を渡してから PR が開くまでの流れを説明して" --plugin-dir . --settings '{"outputStyle":"mini-stack:mini-sketch"}' --allowedTools "Read Grep Glob" < /dev/null
```

```bash
claude -p "このリポジトリの hooks は UserPromptSubmit を使ってる？" --plugin-dir . --settings '{"outputStyle":"mini-stack:mini-sketch"}' --allowedTools "Read Grep Glob" < /dev/null
```

1 つ目に図があり、2 つ目が図も表も無い 1〜2 文なら通っています。返答は毎回変わるので、直した時は 3 回ずつ走らせます。似た依頼で 3 回ずつ走らせた時は、3 回とも通りました (2026-12-22、Opus 5.6)。名前を間違えてもエラーは出ず、いつもの返答になります。
