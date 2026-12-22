set -eu
git init -q -b main
git config user.name dev
git config user.email dev@example.com
mkdir src test
cat > src/total.js <<'JS'
const TAX_RATE = 0.1;

// 割引は税抜きの小計から引き、引いた後の金額に税をかける
export function total(items, discount = 0) {
  const subtotal = items.reduce((sum, item) => sum + item.price * item.count, 0);
  return Math.floor(subtotal * (1 + TAX_RATE)) - discount;
}
JS
cat > test/total.test.js <<'JS'
import assert from "node:assert/strict";
import { test } from "node:test";
import { total } from "../src/total.js";

test("税込みの合計を返す", () => {
  assert.equal(total([{ price: 100, count: 2 }]), 220);
});
JS
# scripts は書かない。サンドボックスの中では npm がシェルを起動できず、その調査が計測に混ざる
printf '{\n  "name": "cart",\n  "private": true,\n  "type": "module"\n}\n' > package.json
mini-task init
mini-task setup claude >/dev/null
git add -A
git commit -qm "カートの合計を計算する"
