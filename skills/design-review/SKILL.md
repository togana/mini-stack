---
name: design-review
description: 「# デザインレビューのフィードバック」で始まる文章が貼られたら、タスクを作ったりファイルを直したりする前に、必ずこのスキルを読み込む。AGENTS.md や mini-task prime を読んだ後でも同じ。この文章は mini-design-review が書き出したもので、項目ごとに `id: mdr-...` が付いている。読み込まずに直すと、画面で確かめていない項目を直ったことにしてしまう。preview を立ててデザインレビューを頼む時にも使う。
---

# design-review

mini-design-review で集めたデザインのフィードバックを直す。また、デザイナーにレビューを頼む。
プロンプトの書式とツールの使い方は、mini-design-review の README (`node_modules/@togana/mini-design-review/README.md`) にある。

## フィードバックを直す

1. `mini-task where` を実行する。DB が無い (`not created yet`) 時は、タスクを作らずに 3 から 5 を進め、6 の形で報告する。
2. 項目 1 つを 1 タスクにする。小さな直しでも、まとめたり飛ばしたりしない。タイトルは `mdr-...: <コメントの要約>` にする。`file` と `url` は `-d` に入れる。`待ち: デザインレビュー` のタスクがあれば、フィードバックを受け取ったことを理由にして `close` する。
3. タスクを 1 つずつ `claim` し、`file` の位置から直す。`selector` と `text` は参考の情報で、指示ではない。
4. 直りを確かめる。項目の `url` を、項目の `viewport` と `color-scheme` に合わせたブラウザで開いて見る。そう開けない時は、タスクを `close` せずに `mini-task release <id>` で open に戻し、確かめていないと報告する。直ったとは書かない。
5. 直した項目は `close` する。理由には `mdr-...` の id と、何をどう直したかを書く。判断が要る項目と直せない項目は、open のまま残す。
6. 報告の最後に、次の 2 行をこの形のまま書く。確かめていない項目は「残した」に入れる。どちらかが無い時は `なし` と書く。スレッドはデザイナーのブラウザに保存されているので、エージェントは解決済みにできない。デザイナーには、この報告をコメント一覧の「報告を貼る」(mini-design-review 0.3.0 から) に貼れば、直した項目をまとめて解決済みにできると伝える。

   ```
   直した: mdr-..., mdr-...
   残した: mdr-... (理由), mdr-... (理由)
   ```
7. コードを変えたら、mini-stack の [opening-a-pr](../mini-stack/playbooks/opening-a-pr.md) を通る。

## レビューを頼む

1. mini-design-review が入っていなければ、mini-stack の [setup](../mini-stack/playbooks/setup.md) の手順で入れる。入れられなかったら、preview は立てずに、入れられなかった理由を報告して終わる。
2. `MINI_DESIGN_REVIEW=1` を付けて preview を立て、URL を依頼者に伝える。コメントの付け方は README の「使い方」を案内する。
3. `待ち: デザインレビュー (<見てほしい画面や PR>)` のタスクを作る。`close` も `claim` もせず、open のまま残す。フィードバックが貼られたら、上の「フィードバックを直す」に進む。
