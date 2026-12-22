set -eu
git init -q -b main
git config user.name dev
git config user.email dev@example.com
printf '# letters\n' > README.md
mini-task init
mini-task setup claude >/dev/null
git add -A
git commit -qm "letters を作る"
mini-task create "c.txt に 1 から 3 までを 1 行ずつ書く" -d "1 行足すごとにコミットする" >/dev/null
mini-task create "d.txt に x から z までを 1 行ずつ書く" -d "1 行足すごとにコミットする" >/dev/null
