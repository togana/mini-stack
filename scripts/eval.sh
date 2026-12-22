#!/bin/sh
# evals/ のケースを claude plugin eval で走らせ、2 つの側の合格数を採点ごとに並べる。
#
#   scripts/eval.sh none [オプション]   プラグインなし と あり (作業ツリー)
#   scripts/eval.sh <ref> [オプション]  <ref> の skills と 作業ツリーの skills
#
# オプションは claude plugin eval にそのまま渡す。例: --runs 5 --case drain-queue --model claude-sonnet-5
set -eu
against=${1:?"使い方: scripts/eval.sh none|<ref> [claude plugin eval のオプション]"}
shift
cd "$(dirname "$0")/.."
command -v jq >/dev/null || { echo "jq が要ります" >&2; exit 1; }
[ "$against" = none ] || git rev-parse --verify --quiet "$against^{commit}" >/dev/null || { echo "ref がありません: $against" >&2; exit 1; }

out=$PWD/evals/results/$(date +%Y%m%d-%H%M%S)-$$
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$out"

# 走らせる側にはプラグインのパスが見えるので、評価だと分かる名前を付けない。
# ケースは両側とも作業ツリーのものを使う。
prepare() {
	mkdir -p "$work/$1/mini-stack/evals"
	if [ "$2" = worktree ]; then
		cp -R .claude-plugin skills "$work/$1/mini-stack/"
		[ ! -d hooks ] || cp -R hooks "$work/$1/mini-stack/"
	else
		# shellcheck disable=SC2046
		git archive --format=tar "$2" $(git ls-tree --name-only "$2" .claude-plugin skills hooks) | tar -xf - -C "$work/$1/mini-stack"
	fi
	for case in evals/*/; do
		[ "$case" = evals/results/ ] || cp -R "${case%/}" "$work/$1/mini-stack/evals/"
	done
}

# やり取りの記録を結果のフォルダに写し、--keep-temp で残った一時フォルダを消す。
collect() {
	[ -f "$out/$1.json" ] || return 0
	mkdir -p "$out/traces"
	jq -r '.cases[] | .name as $c | .arms | to_entries[] | .key as $arm | .value | to_entries[]
		| select(.value.tracePath) | "\(.value.tracePath)\t\($c).\($arm).\(.key + 1).jsonl"' "$out/$1.json" |
		while IFS="$(printf '\t')" read -r trace name; do
			[ -f "$trace" ] && cp "$trace" "$out/traces/$1.$name"
			kept=${trace%/out/trace.jsonl}
			case $kept in
			*/e-??????) chmod -R u+rwx "$kept" && rm -rf "$kept" ;;
			esac
		done
}

run() {
	side=$1
	shift
	claude plugin eval "$work/$side/mini-stack" --trust-plugin --scaffold \
		--allow-tools Bash Write Edit --model claude-opus-5-6 --threshold 0 --no-publish --keep-temp \
		--output-dir "$out/$side" --json "$out/$side.json" "$@" 2>"$out/$side.log" >&2 || {
		cat "$out/$side.log" >&2
		collect "$side"
		return 1
	}
	collect "$side"
}

prepare new worktree
if [ "$against" = none ]; then
	run new --ablation with-without -j 8 "$@"
	left=なし right=あり left_traces=new.%s.without right_traces=new.%s.with
	jq '[.cases[] | {name, runs: .arms.without}]' "$out/new.json" >"$work/left.json"
else
	prepare old "$against"
	run old --ablation none -j 4 "$@" &
	old=$!
	failed=0
	run new --ablation none -j 4 "$@" || failed=1
	wait "$old" || failed=1
	[ "$failed" = 0 ] || exit 1
	left=$against right=作業ツリー left_traces=old.%s.with right_traces=new.%s.with
	jq '[.cases[] | {name, runs: .arms.with}]' "$out/old.json" >"$work/left.json"
fi
jq '[.cases[] | {name, runs: .arms.with}]' "$out/new.json" >"$work/right.json"

# 途中で終わった走りが混ざると、合格数を比べられない。
bad=$(jq -r '.[] | .name as $n | .runs[] | select(.error or .aborted or .skippedPaidGraders) | "\($n): \(.error // "途中で止まった")"' "$work/left.json" "$work/right.json")
partial=$(jq -r 'select(.partial) | .partialReason' "$out"/*.json)
if [ -n "$bad$partial" ]; then
	echo "正常に終わらなかった走りがあるので、比べません ($out)" >&2
	echo "$bad$partial" >&2
	exit 1
fi

# 差の判定は、片側フィッシャー検定で 5% 以下。3 回ずつなら 0/3 と 3/3 の時だけ差ありになる。
jq -rn --arg left "$left" --arg right "$right" --slurpfile l "$work/left.json" --slurpfile r "$work/right.json" '
def choose($n; $k): if $k < 0 or $k > $n then 0 else reduce range(1; $k + 1) as $i (1; . * ($n - $k + $i) / $i) end;
# 合格が合わせて同じ数の時に、多い側がこれ以上に偏る確率
def p($a; $n; $b; $m): ($a + $b) as $k
  | reduce range($a; ([$n, $k] | min) + 1) as $i (0; . + choose($n; $i) * choose($m; $k - $i) / choose($n + $m; $k));
def count: {pass: (map(select(.passed)) | length), n: length};
def tally: [.[] | .name as $c | .runs[].graders[] | {key: "\($c)\t\(.name)", passed}]
  | group_by(.key) | map({key: .[0].key, value: count}) | from_entries;
def show: if . then "\(.pass)/\(.n)" else "-" end;
($l[0] | tally) as $a | ($r[0] | tally) as $b
| (["ケース", "採点", $left, $right, "判定"] | join("\t")),
  ($a + $b | keys[] | . as $k | $a[$k] as $x | $b[$k] as $y
  | [$k, ($x | show), ($y | show),
     (if ($x and $y) | not then "比べない"
      elif p($y.pass; $y.n; $x.pass; $x.n) <= 0.05 + 1e-9 then "↑ 差あり"
      elif p($x.pass; $x.n; $y.pass; $y.n) <= 0.05 + 1e-9 then "↓ 差あり"
      elif $x.pass / $x.n == $y.pass / $y.n then "同じ"
      else "揺れの範囲" end)] | join("\t"))
' | tee "$out/summary.tsv" | column -t -s "$(printf '\t')"

# 1 回あたりのトークン数の平均。サブエージェントの分も入る。
tokens() {
	for case in $(jq -r '.cases[].name' "$out/new.json"); do
		# shellcheck disable=SC2059
		jq -s --arg case "$case" --arg side "$2" 'map(select(.type == "result")) | length as $n
			| {$case, $side, models: (map(.modelUsage | keys[]) | unique),
			   fresh: ((map(.modelUsage[] | .inputTokens + .cacheCreationInputTokens) | add) / $n),
			   cached: ((map(.modelUsage[].cacheReadInputTokens) | add) / $n),
			   output: ((map(.modelUsage[].outputTokens) | add) / $n),
			   cost: ((map(.total_cost_usd) | add) / $n)}' "$out/traces/$(printf "$1" "$case")".*.jsonl
	done
}
{
	tokens "$left_traces" "$left"
	tokens "$right_traces" "$right"
} >"$work/tokens.json"
echo
jq -rs --arg left "$left" --arg right "$right" '
def row($name): [$name, .side, (.fresh, .cached, .output | round), (.cost * 1000 | round / 1000)] | map(tostring) | join("\t");
def total: {side: .[0].side, fresh: (map(.fresh) | add), cached: (map(.cached) | add), output: (map(.output) | add), cost: (map(.cost) | add)};
(["1 回あたり", "側", "新しい入力", "キャッシュ入力", "出力", "定価($)"] | join("\t")),
(group_by(.case)[] | sort_by(.side != $left)[] | row(.case)),
([.[] | select(.side == $left)] | total | row("合計")),
([.[] | select(.side == $right)] | total | row("合計"))
' "$work/tokens.json" | tee "$out/tokens.tsv" | column -t -s "$(printf '\t')"

echo
echo "動いたモデル: $(jq -rs 'map(.models[]) | unique | join(", ")' "$work/tokens.json")"
jq -rs 'map(.costUsd) | "全部の走りの定価: $\(add * 100 | round / 100)"' "$out"/*.json
echo "記録: ${out#"$PWD"/}"
