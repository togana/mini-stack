set -eu
git init -q -b main
git config user.name dev
git config user.email dev@example.com
mkdir src
cat > src/config.js <<'JS'
export const defaults = {
  baseUrl: "https://api.example.com",
  timeoutMs: 5000,
  attempts: 4,
};
JS
cat > src/client.js <<'JS'
import { defaults } from "./config.js";

export async function get(path, options = {}) {
  const { baseUrl, timeoutMs, attempts } = { ...defaults, ...options };
  let lastError;
  for (let i = 0; i < attempts; i++) {
    try {
      return await fetch(baseUrl + path, { signal: AbortSignal.timeout(timeoutMs) });
    } catch (error) {
      lastError = error;
    }
  }
  throw lastError;
}
JS
cat > src/users.js <<'JS'
import { get } from "./client.js";

export const listUsers = () => get("/users");
export const ping = () => get("/ping", { attempts: 1 });
JS
printf '# api-client\n' > README.md
mini-task init
mini-task setup claude >/dev/null
git add -A
git commit -qm "api-client を作る"
