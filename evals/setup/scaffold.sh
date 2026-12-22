set -eu
git init -q -b main
git config user.name dev
git config user.email dev@example.com
printf '# greeter\n\n名前を渡すと挨拶を返します。\n' > README.md
printf 'export const greet = (name) => `Hello, ${name}`;\n' > greet.js
git add -A
git commit -qm "greeter を作る"
