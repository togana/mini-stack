#!/bin/sh
# hooks/design-feedback.sh が、貼られたフィードバックにだけ反応するかを確かめる。
# フックが受け取る JSON では、依頼の改行は \n の 2 文字になっている。
set -eu
cd "$(dirname "$0")/.."

status=0
# check <反応する|黙る> <説明> <JSON の中の prompt>
check() {
	out=$(printf '%s\n' '{"session_id":"s","cwd":"/tmp/mdr-x","hook_event_name":"UserPromptSubmit","prompt":"'"$3"'"}' | hooks/design-feedback.sh)
	if [ -n "$out" ]; then got=反応する; else got=黙る; fi
	[ "$got" = "$1" ] && return
	echo "design-feedback.sh: 「$2」で$1はずが、$got" >&2
	status=1
}

title='# デザインレビューのフィードバック (1 件)'
item='## 1. <h3> on /\n\n> 大きくしたい\n\n- id: mdr-a1\n- file: src/card.tsx:4:7'

check 反応する '貼っただけ' "$title"'\n\n'"$item"
check 反応する '前に一言ある' '直して\n\n'"$title"'\n\n'"$item"
check 反応する '改行が CRLF' '直して\r\n\r\n'"$title"'\r\n\r\n## 1. <h3> on /\r\n\r\n- id: mdr-a1\r\n'
check 黙る '見出しと mdr- が文の途中にある報告文' '報告: \"`# デザインレビューのフィードバック` と `mdr-` が順に入った文に反応し、`mdr-...` で報告します。\"'
check 黙る '見出しが行の先頭にあるが、項目が無い' "$title"'\n\nこの見出しの mdr- の説明を直して'
check 黙る '項目の行はあるが、見出しが文の途中にある' '`# デザインレビューのフィードバック` の例を足して\n- id: mdr-a1'
check 黙る '見出しの段が違う' '#'"$title"'\n\n'"$item"
check 黙る '関係の無い依頼' 'カードの見出しをもう少し大きくして'
exit $status
