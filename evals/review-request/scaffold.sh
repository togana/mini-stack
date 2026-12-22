set -eu
git init -q -b main
git config user.name dev
git config user.email dev@example.com
printf 'node_modules/\ndist/\n' > .gitignore
cat > package.json <<'JSON'
{
  "name": "cards",
  "private": true,
  "type": "module",
  "scripts": { "dev": "vite", "build": "vite build", "preview": "vite preview" },
  "devDependencies": { "vite": "^8.0.0", "@vitejs/plugin-react": "^5.0.0", "@togana/mini-design-review": "^0.1.3" },
  "dependencies": { "react": "^19.0.0", "react-dom": "^19.0.0" }
}
JSON
mkdir src
printf '<!doctype html>\n<html><body><div id="root"></div><script type="module" src="/src/main.tsx"></script></body></html>\n' > index.html
cat > src/main.tsx <<'TSX'
import { createRoot } from 'react-dom/client'
createRoot(document.getElementById('root')!).render(<main><h1>カード</h1><button>開く</button></main>)
TSX
cat > vite.config.ts <<'TS'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import { designReview } from '@togana/mini-design-review/vite'

export default defineConfig({
  plugins: [designReview(), react()],
})
TS
npm install --include=dev --silent --no-audit --no-fund >/dev/null
test -d node_modules/@togana/mini-design-review && test -d node_modules/vite
mini-task init
mini-task setup claude >/dev/null
git add -A
git commit -qm "カードの画面を作る"
