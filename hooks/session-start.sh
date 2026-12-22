#!/bin/sh
# --scope local で入れたリポジトリでは、/mini-stack:mini-stack を付けない依頼も mini-stack の手順で進めるよう伝える。
# 全部のリポジトリに入れた時は黙る。どのリポジトリでも setup が走ってしまうからである。
# worktree に settings.local.json の写しが無いことがあるので、元のチェックアウトも見る。
dir=${CLAUDE_PROJECT_DIR:-$PWD}
common=$(git -C "$dir" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) && main=${common%/.git} || main=$dir
grep -qs '"mini-stack@[^"]*"[[:space:]]*:[[:space:]]*true' "$dir/.claude/settings.local.json" "$main/.claude/settings.local.json" || exit 0
root=$(cd "$(dirname "$0")/.." && pwd)
cat <<TEXT
このリポジトリでは、/mini-stack:mini-stack が付いていない依頼も、mini-stack の手順で進めます。作業を頼まれたら、タスクを作ったりファイルを直したりする前に、$root/skills/mini-stack/SKILL.md を Read で読み、その手順に従ってください。AGENTS.md や mini-task prime を読んだ後でも同じです。
読まずに進めてよいのは、次の時だけです。
- 1 回で答えられる質問や雑談。
- 依頼者が / でほかのスキルを呼んだ時と、デザインレビューのフィードバックが貼られた時。そのスキルの手順に従う。
- もう読んだ後の、同じ作業の続き。
TEXT
