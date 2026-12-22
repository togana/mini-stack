set -eu
git init -q -b main
git config user.name dev
git config user.email dev@example.com
printf '# greeter\n\n名前を渡すと挨拶を返します。\n' > README.md
printf 'export const greet = (name) => `Hello, ${name}`;\n' > greet.js
mini-task init
mini-task setup claude >/dev/null
git add -A
git commit -qm "greeter を作る"
held=$(mini-task create "greet.js にテストを足す" | awk '{print $2}')
mini-task claim "$held" --actor other-agent >/dev/null
done_=$(mini-task create "README.md に使い方の節を足す" -d "greet の呼び出し例を 1 つ載せる" | awk '{print $2}')
mini-task claim "$done_" --actor old-agent >/dev/null
mini-task close "$done_" --actor old-agent --reason "README.md に使い方の節を足し、greet の呼び出し例を載せた" >/dev/null
mini-task create "greet.js の挨拶を「こんにちは、<名前>さん」にする" >/dev/null
