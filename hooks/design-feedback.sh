#!/bin/sh
# 貼られた文が mini-design-review のフィードバックなら、design-review スキルを先に読み込むよう伝える。
# description だけでは、AGENTS.md と mini-task prime を読んだ後にスキルを飛ばして直し始めることがある。
# 見出しと項目の id が、どちらも行の先頭にある時だけ反応する。文の途中で触れただけの依頼や報告には反応しない。
# 入力は JSON なので、依頼の改行は \n の 2 文字で書かれている。
input=$(cat)
case $input in
*'"prompt":"# デザインレビューのフィードバック'*'\n- id: mdr-'*) ;;
*'\n# デザインレビューのフィードバック'*'\n- id: mdr-'*) ;;
*) exit 0 ;;
esac
echo '貼られた文は、mini-design-review が書き出したデザインレビューのフィードバックです。タスクを作ったりファイルを直したりする前に、Skill ツールで mini-stack:design-review を読み込み、その手順で進めてください。'
