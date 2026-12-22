#!/bin/sh
# hooks/design-feedback.sh が貼られたフィードバックにだけ、hooks/session-start.sh が local で入れたリポジトリでだけ反応するかを確かめる。
# design-feedback.sh が受け取る JSON では、依頼の改行は \n の 2 文字になっている。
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
# check_start <反応する|黙る> <説明> <セッションのフォルダ>
check_start() {
	out=$(CLAUDE_PROJECT_DIR=$3 hooks/session-start.sh </dev/null)
	if [ -n "$out" ]; then got=反応する; else got=黙る; fi
	[ "$got" = "$1" ] && return
	echo "session-start.sh: 「$2」で$1はずが、$got" >&2
	status=1
}

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git init -q "$work/repo"
git -C "$work/repo" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m init
git -C "$work/repo" worktree add -q "$work/tree" 2>/dev/null
mkdir "$work/repo/.claude" "$work/plain"
check_start 黙る 'local の設定が無い' "$work/repo"
check_start 黙る 'git のリポジトリでない' "$work/plain"
echo '{"enabledPlugins":{"mini-stack@mini-stack":false}}' > "$work/repo/.claude/settings.local.json"
check_start 黙る 'local で無効にしている' "$work/repo"
echo '{"enabledPlugins":{"mini-stack@mini-stack": true}}' > "$work/repo/.claude/settings.local.json"
check_start 反応する 'local で入れている' "$work/repo"
check_start 反応する '設定の写しが無い worktree' "$work/tree"
exit $status
