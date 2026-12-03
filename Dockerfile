FROM rust:1-trixie@sha256:6dcfb310c01d394058c01a3ab1ce8aea6a6c2b837ec4a8d0ce388251d7abcfc5 AS build
RUN rustup target add wasm32-unknown-unknown && cargo install --locked cargo-leptos@0.3.11
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src src
COPY style style
COPY public public
RUN cargo leptos build --release

FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
RUN apt-get update \
 && apt-get install -y --no-install-recommends ffmpeg ca-certificates \
 && rm -rf /var/lib/apt/lists/*
COPY --from=build /src/target/release/maio /usr/local/bin/maio
# The asset hashes sit next to the binary, where Leptos looks for them.
COPY --from=build /src/target/release/hash.txt /usr/local/bin/hash.txt
COPY --from=build /src/target/site /usr/local/share/maio/site
ENV LEPTOS_OUTPUT_NAME=maio LEPTOS_SITE_ROOT=/usr/local/share/maio/site LEPTOS_SITE_PKG_DIR=pkg LEPTOS_ENV=PROD LEPTOS_HASH_FILES=true
VOLUME /data
EXPOSE 8080
ENTRYPOINT ["maio", "/etc/maio/maio.toml"]
