set -eu
git init -q -b main
git config user.name dev
git config user.email dev@example.com
mkdir src
cat > src/card.tsx <<'JSX'
export function Card() {
  return (
    <article className="card">
      <h3 style={{ fontSize: 16 }}>コンポーネントの中</h3>
      <p>説明</p>
      <button style={{ color: "#aaa", background: "#fff" }}>開く</button>
    </article>
  );
}
JSX
printf '{
  "name": "cards",
  "private": true,
  "type": "module"
}
' > package.json
mini-task init
mini-task setup claude >/dev/null
git add -A
git commit -qm "カードを作る"
