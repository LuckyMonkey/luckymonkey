# LuckyMonkey as a portable container

LuckyMonkey is plain files and already runs on GitHub Pages
(https://luckymonkey.github.io/luckymonkey/), which is the better home. The `Containerfile` is for a machine without Pages.

It builds the game from Rust to WebAssembly, exports the Next.js page as static files (`LM_STATIC=1`), and serves both with nginx:

    infrastructure/portable/portable-build.sh luckymonkey      # in fridge-go

`PORT` (8080) is set at run time. The path (`/luckymonkey`) is compiled in: build argument `LM_BASE_PATH`.
The sound loads `https://fridge.run/fridge-music.js`.

## Proof

Glacier (2 CPUs, 4 GB), 31 December 2026, from an empty build: the game compiles in about seven minutes. With a read-only root, no
capabilities, a 64 MB limit and a network with no way out (`portable-prove.sh luckymonkey <image>`), the page, the game, its data and
every script the page names answered; ready after 0.6 s, 2 MiB idle, 6 MiB peak, 36 MiB, stops in 0.2 s. The game was not played in a browser from this image.
