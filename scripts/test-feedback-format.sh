#!/bin/sh
# npm の @togana/mini-design-review が書き出すフィードバックに、hooks/design-feedback.sh が反応するかを確かめる。
# npm につなぐので、check.sh からは走らせない。
#
#   scripts/test-feedback-format.sh           npm の latest で確かめる
#   scripts/test-feedback-format.sh <指定>    npm pack が受け取る版かフォルダで確かめる
set -eu
cd "$(dirname "$0")/.."
hook=$PWD/hooks/design-feedback.sh
spec=${1:-@togana/mini-design-review@latest}

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
package=$work/node_modules/@togana/mini-design-review
mkdir -p "$package"
# 使う runtime は依存を読み込まないので、中身を取り出すだけで動く。
npm pack "$spec" --ignore-scripts --silent --pack-destination "$work" >/dev/null || {
	echo "$spec を取ってこられません" >&2
	exit 1
}
tar -xzf "$work"/*.tgz -C "$package" --strip-components=1

cat >"$work/input.mjs" <<'JS'
import { buildPrompt } from "@togana/mini-design-review/runtime";

const thread = (id, text) => ({
  id,
  path: "/",
  createdAt: 1,
  resolvedAt: null,
  anchor: { source: "src/card.tsx:4:7", sourceDepth: 0, tag: "h3", selector: "h3", text: "カード" },
  comments: [{ id: `${id}-1`, text, createdAt: 1 }],
});
const prompt = buildPrompt([thread("a1", "大きくしたい"), thread("b2", "余白を広げたい")], {
  origin: "http://localhost:5173",
});
console.log(JSON.stringify({ hook_event_name: "UserPromptSubmit", prompt }));
JS
node "$work/input.mjs" >"$work/input.json"

version=$(node -p 'require(process.argv[1]).version' "$package/package.json")
if [ -z "$("$hook" <"$work/input.json")" ]; then
	echo "design-feedback.sh が、mini-design-review $version の書き出した文に反応しません:" >&2
	node -p 'require(process.argv[1]).prompt' "$work/input.json" >&2
	exit 1
fi
echo "design-feedback.sh は、mini-design-review $version の書き出した文に反応します"
