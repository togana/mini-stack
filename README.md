# mini-stack

Claude Code に開発を頼むと、何をしたかと、なぜそうしたかを記録しながら進めるプラグインです。

```mermaid
flowchart LR
    A["依頼する"] --> B["依頼に合う<br>進め方を選ぶ"]
    B --> C["タスクに分けて進め、<br>決めたことと理由を残す"]
    C -->|コミットする変更がある| D["経緯を本文に入れて<br>PR を開く"]
    C -->|変更が無い| E["結果をタスクの<br>close の理由に残す"]
```

個人で使う前提です。記録はリポジトリごとの DB に残り、ほかの人やマシンとは共有しません。

## 入れる

先に、タスクと決めたことを記録する [mini-task](https://github.com/togana/mini-task) と、PR を開く [GitHub CLI](https://cli.github.com/) (`gh`) を入れます。mini-task がもう入っている時は、最新の版に上げます。次に、使うリポジトリの中で実行します。

```bash
claude plugin marketplace add togana/mini-stack --scope local
```

```bash
claude plugin install mini-stack@mini-stack --scope local
```

設定は `.claude/settings.local.json` に書かれ、コミットされません。次に始めたセッションから使えます。全部のリポジトリで使うなら、2 つとも `--scope local` を外します。

Skills に `mini-stack`、`design-review`、`draw` が出れば、入っています。

```bash
claude plugin details mini-stack@mini-stack
```

### 最初の依頼で、リポジトリに足されるもの

mini-task の DB かフックが無いリポジトリでは、先に足りないものを足してコミットし、終わったら元の依頼に戻ります。

| 足すもの | 中身 |
| --- | --- |
| `AGENTS.md` | エージェント向けの mini-task の使い方 |
| `.claude/settings.local.json` | mini-task のフック。コミットはされない。worktree で頼んでも、元のチェックアウトのファイルに入る |
| `.mini-task/` | タスクの DB。コミットはされない |
| `package.json`、lockfile、Vite か Next.js の設定 | preview の画面にコメントを付ける [mini-design-review](https://github.com/togana/mini-design-review)。Vite か Next.js で JSX か TSX を書いているリポジトリだけ。使える版は mini-design-review の README にある |

mini-design-review を入れられない時は、変更を戻し、`待ち: mini-design-review を入れる` のタスクを残して先へ進みます。

## 使う

`--scope local` で入れたリポジトリでは、いつもどおりに依頼します。全部のリポジトリに入れた時は、依頼の前に `/mini-stack:mini-stack` を付けます。

| 依頼の例 | どう進むか |
| --- | --- |
| 「mini-task を入れて」 | [足りない設定を足す](#最初の依頼でリポジトリに足されるもの) |
| 「並び替えを足して」「保存に失敗するのを直して」 | PR まで進める。バグは、直す前に再現するか、失敗するテストを書く |
| 「溜まっているタスクを片付けて」 | `待ち: ` で始まるもの以外を順に進める |
| 「この API の使われ方を調べて」「この機能はやらないと記録して」 | 結果をタスクの close の理由に残す |
| 「前回の続きから」 | 途中のタスクを引き継ぐ。ほかのエージェントが持っているものには触らない |
| 「PR を開いて」 | 記録した経緯を本文に入れて開く |
| 「CI が通ったらマージして」「マージして公開して」 | 頼んだ段まで進める。頼まれずにマージや公開はしない。公開の手順は、そのリポジトリの README や workflow に従う |
| 「マージ済みのブランチと worktree を消して」 | マージ済みで、消えて困るファイルも着手中のタスクも無いものだけを消す。ほかは残し、理由を伝えて聞く |
| 「この処理の流れを図で見せて」 | [図に描く](#図で見せてもらう) |
| 「今週やったことをまとめて」 | `mini-task report` の出力を見せる |

- 待っていることは、`待ち: ` で始まる open のタスクに残ります。`mini-task list` で見られます。
- remote や GitHub のリポジトリが無い時は、作る前に聞きます。

### デザインレビュー

| すること | 頼み方 | 結果 |
| --- | --- | --- |
| レビューを頼む | 「一覧ページのデザインレビューを頼みたい」 | コメントを付けられる preview の URL が返る |
| フィードバックを直す | mini-design-review が書き出した文を、そのまま貼る | `mdr-` の項目ごとに直し、最後に `直した:` と `残した:` の 2 行で報告する |

画面で確かめられなかった項目は、直ったことにせず open のまま残します。コメントを解決済みにするのはデザイナーです。報告をコメント一覧の「報告を貼る」に貼ると、直した項目をまとめて解決済みにできます (mini-design-review 0.3.0 から)。

### 図で見せてもらう

「〜を図で見せて」「変更の前と後を図で比べて」のように頼むと、コードや設定を読んでから図に描きます。`/mini-stack:draw` に続けて書いても同じです。

| 頼み方 | 描く場所 |
| --- | --- |
| 何も付けない | 会話の中。図を表示できない端末では、罫線と矢印の図 |
| 「README に足して」「PR に入れて」 | Mermaid |
| 「HTML のファイルで」 | 頼んだ形式のファイル |

### 返答を図で受け取る

上の `draw` は、頼んだ時だけ図を描きます。頼まなくても図や表で返してほしい時は、こちらを使います。

output style の `mini-sketch` を選ぶと、流れは図、比較は表、すぐ答えられる質問は 1〜2 文で返ります。選ぶには、リポジトリの `.claude/settings.local.json` に次の行を足します。

```json
"outputStyle": "mini-stack:mini-sketch"
```

output style は同時に 1 つしか使えないので、それまで選んでいたものは外れます。

## 更新する、外す

入れたリポジトリごとに、その中で実行します。

更新した後は、Claude Code を立ち上げ直します。

```bash
claude plugin marketplace update mini-stack
```

```bash
claude plugin update mini-stack@mini-stack
```

外す時は次の 2 つです。`--scope local` を付けずに入れたなら、外す時も付けません。

```bash
claude plugin uninstall mini-stack@mini-stack --scope local
```

```bash
claude plugin marketplace remove mini-stack --scope local
```

## 開発

ファイルの役割、検査、評価の手順は [docs/development.md](docs/development.md) にあります。

`mini-sketch` は [toy-crane/skills](https://github.com/toy-crane/skills) の `at-a-glance` に、`draw` の描き方は [visual-explainer](https://github.com/nicobailon/visual-explainer) と [diagram-design](https://github.com/cathrynlavery/diagram-design) に倣っています。
