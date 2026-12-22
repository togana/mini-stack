#!/bin/sh
# マニフェストと skills を検査し、Markdown の相対リンクの先があるかを確かめる。
set -eu
cd "$(dirname "$0")/.."

claude plugin validate --strict .
claude plugin validate --strict .claude-plugin/plugin.json
claude plugin validate --strict skills

status=0
for file in $(git ls-files --cached --others --exclude-standard '*.md'); do
	dir=$(dirname "$file")
	for target in $(grep -o '](\([^)#:]*\))' "$file" | sed 's/^](//; s/)$//'); do
		if [ ! -e "$dir/$target" ]; then
			echo "$file: リンク先がありません: $target" >&2
			status=1
		fi
	done
done
exit $status
