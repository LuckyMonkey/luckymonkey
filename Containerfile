# Lucky Monkey as one self-contained image: the game (Bevy, WebAssembly) and its page built from source, served by nginx.
# The page is the production page (same Next.js, same version) exported to files, so there is no Node at run time.
# LM_BASE_PATH is compiled into the page: to serve it somewhere other than /luckymonkey, build again with that value.
# Build with fridge-go infrastructure/portable/portable-build.sh (it makes the shared base first). docs/PORTABLE.md
ARG BASE=portable-static:1.27

FROM rust:1.99-slim@sha256:f6c4a35d21dbb3c89d7a8d056c193e94fc09037f2b58dd858b09c39a47dd02d7 AS game
RUN rustup target add wasm32-unknown-unknown
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates && rm -rf /var/lib/apt/lists/*
# the released wasm-bindgen, at the version the game is locked to
RUN curl -fsSL https://github.com/wasm-bindgen/wasm-bindgen/releases/download/0.2.129/wasm-bindgen-0.2.129-x86_64-unknown-linux-musl.tar.gz | tar -xz -C /usr/local/bin --strip-components=1
WORKDIR /src
COPY game ./game
# the board's background is compiled into the game from here
COPY public/images ./public/images
RUN cd game && cargo build --release --locked -j 2 --target wasm32-unknown-unknown \
 && wasm-bindgen --target web --no-typescript --out-dir /out target/wasm32-unknown-unknown/release/luckymonkey.wasm \
 && mkdir -p /out/data && cp data/*.json /out/data/

FROM node:20-alpine@sha256:fb4cd12c85ee03686f6af5362a0b0d56d50c58a04632e6c0fb8363f609372293 AS page
WORKDIR /site
ENV NEXT_TELEMETRY_DISABLED=1 LM_STATIC=1
ARG LM_BASE_PATH=/luckymonkey
ENV LM_BASE_PATH=${LM_BASE_PATH}
# the versions of the shared fridge-next runtime
RUN npm init -y >/dev/null && npm install --no-audit --no-fund next@14.2.35 react@18.3.1 react-dom@18.3.1 typescript@5.6.3 @types/node@20.17.6 @types/react@18.3.12 @types/react-dom@18.3.1 tailwindcss@3.4.14 postcss@8.4.49 autoprefixer@10.4.20
COPY package.json next.config.mjs postcss.config.mjs tailwind.config.ts tsconfig.json ./
COPY app ./app
COPY lib ./lib
COPY public ./public
COPY --from=game /out ./public/game
RUN npx next build

FROM ${BASE}
ARG LM_BASE_PATH=/luckymonkey
ENV BASE_PATH=${LM_BASE_PATH}
USER root
COPY --from=page /site/out/ /srv/www/
RUN portable-gzip /srv/www
USER 101:101
