#!/bin/sh
# 貼られた文が mini-design-review のフィードバックなら、design-review スキルを先に読み込むよう伝える。
# description だけでは、AGENTS.md と mini-task prime を読んだ後にスキルを飛ばして直し始めることがある。
input=$(cat)
case $input in
*'# デザインレビューのフィードバック'*'mdr-'*) ;;
*) exit 0 ;;
esac
echo '貼られた文は、mini-design-review が書き出したデザインレビューのフィードバックです。タスクを作ったりファイルを直したりする前に、Skill ツールで mini-stack:design-review を読み込み、その手順で進めてください。'
