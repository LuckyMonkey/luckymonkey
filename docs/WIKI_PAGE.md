# dev:luckymonkey

Lucky Monkey is a browser-based isometric jungle network and operations game.
Next.js hosts a Bevy game compiled to WebAssembly. Source: `LuckyMonkey/luckymonkey`;
`main` is the live code. See [build and deploy](build-deploy.md) and [gameplay](gameplay.md).

## Routes and API

Production is `https://go.fridge.run/luckymonkey/`; Next.js uses basePath
`/luckymonkey` (`LM_BASE_PATH` at build time). The page loads
`/luckymonkey/game/luckymonkey.js`, its matching wasm and
`/luckymonkey/game/data/{world,npcs,tuning}.json`, plus sound assets. There is
no application API or server-side account system. The dev route uses the same
prefix on `https://fridge.taila8bd9.ts.net:8451/luckymonkey/`.

## Sign-in and data

The production game is public; it does not require sign-in. Dev access is behind
the existing tailnet, house and developer gate. Game world and tuning data are
shipped JSON, not member data; the world is generated from islands and nodes.
Game score history and sound preferences live in the browser's localStorage.
Sound can load `https://fridge.run/fridge-music.js` with a local fallback. The
dev installation must contain only reviewed code and synthetic game data, never
member data or production credentials.

## Build, deploy and rollback

`tools/deploy.sh build` builds the Bevy wasm on the build host; match the
wasm-bindgen CLI to `game/Cargo.lock`. `tools/deploy.sh data` regenerates and
ships JSON; the full script builds and deploys. Its historical Docker/sudo
commands require an authorized build/operator host and must be reviewed for the
current Kubernetes environment. Production runs `fridge-next:14`, mounting
`/srv/apps/luckymonkey` read-only, with `next start` on port 3000; building the
Next output and game assets is required before shipping the code tree. Back up
the complete live code and built assets, then restore that verified tree and
restart the Deployment through the operator procedure to roll back. Preserve the
matching JS/wasm pair and basePath. Terraform hand-off is documented in the
infrastructure checkout's `infrastructure/LUCKYMONKEY_PLAYBOOK.md`.

## Known issues

WebGL2 is required. A mismatched cached JS/wasm pair can produce a black screen;
versioned URLs mitigate it. The Rust build is large and slow on a cold cache;
wasm-bindgen version mismatches fail the build. The music script can contact
fridge.run even in dev. Existing build documentation includes older Docker
hosting instructions; use the Kubernetes operator playbook for current hosting.
