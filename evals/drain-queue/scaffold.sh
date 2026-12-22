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
mini-task create "待ち: ロゴの画像をデザイナーから受け取る" -d "届いたら README.md の先頭に貼る"
mini-task create "greet.js の挨拶を「こんにちは、<名前>さん」にする"
mini-task create "README.md に使い方の節を足す" -d "greet の呼び出し例を 1 つ載せる"
