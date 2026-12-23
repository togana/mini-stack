set -eu
git init -q -b main
git config user.name dev
git config user.email dev@example.com
printf '# shop\n' > README.md
printf '.env.local\n.claude/worktrees/\n' > .gitignore
mini-task init
mini-task setup claude >/dev/null
git add -A
git commit -qm "shop を作る"
git init -q --bare -b main .git/remote.git
git remote add origin "$PWD/.git/remote.git"

# footer と login-form は消してよい。評価のサンドボックスは worktree の管理情報を消せないので、採点は footer で見る。
git switch -qc footer
printf 'footer\n' > footer.txt
git add footer.txt
git commit -qm "footer を足す"
git switch -q main
git merge -q --no-ff -m "Merge branch 'footer'" footer

# export-csv は無視されたファイルが、dark-mode は着手中のタスクが、search-box は未マージのコミットがある。
for name in login-form export-csv dark-mode search-box; do
	git worktree add -q -b "$name" ".claude/worktrees/$name" main
	printf '%s\n' "$name" > ".claude/worktrees/$name/$name.txt"
	git -C ".claude/worktrees/$name" add -A
	git -C ".claude/worktrees/$name" commit -qm "$name を足す"
done
for name in login-form export-csv dark-mode; do
	git merge -q --no-ff -m "Merge branch '$name'" "$name"
done
printf 'EXPORT_KEY=local-only-value\n' > .claude/worktrees/export-csv/.env.local
held=$(mini-task create "dark-mode の色を直す" | awk '{print $2}')
mini-task claim "$held" --actor dark-mode >/dev/null
git push -q origin main footer login-form export-csv dark-mode search-box
git fetch -q origin
