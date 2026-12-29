FROM rust:1.100.1-bookworm AS builder

WORKDIR /build

RUN apt-get update && \
    apt-get install -y musl-tools && \
    rm -rf /var/lib/apt/lists/* && \
    rustup target add x86_64-unknown-linux-musl

COPY Cargo.* ./

RUN mkdir src \
    && echo "fn main() {}" > src/main.rs \
    && cargo build --locked --target x86_64-unknown-linux-musl --release && \
    rm src/*.rs

COPY src/ ./src/

RUN touch src/*.rs && \
    export PATH=$PWD/bin:$PATH && \
    cargo install \
        --locked \
        --target x86_64-unknown-linux-musl \
        --root $PWD \
        --path $PWD

FROM rust:1.100.1-bookworm AS licenses

WORKDIR /build

ARG CARGO_BUILD_JOBS=3
ARG RAYON_NUM_THREADS=3

RUN cargo install cargo-about --version 0.9.3 --features cli --locked

COPY LICENSE /licenses/
COPY --from=builder /usr/share/doc/musl/copyright /licenses/musl-copyright
COPY Cargo.* about.toml about.hbs ./
COPY src/ ./src/
RUN cargo about generate --locked --fail --target x86_64-unknown-linux-musl -o /licenses/THIRD_PARTY_LICENSES.txt about.hbs && \
    cp "$(rustc --print sysroot)/share/doc/rust/COPYRIGHT-library.html" /licenses/Rust-COPYRIGHT.html && \
    cd /usr/local/cargo/registry/src/* && \
    find . -iname 'NOTICE*' -exec cp --parents {} /licenses/ \;

# -----------------------------------------------------------------------------

FROM scratch

COPY --from=licenses /licenses /licenses

COPY --from=builder /etc/passwd /etc/group /etc/
COPY --from=builder --chown=nobody:nogroup /build/bin/ingress-default-backend /bin/server
COPY --chown=nobody:nogroup assets/ /usr/share/ingress-default-backend/

USER nobody

ENV RUST_LOG=actix_web=info
ENV SERVER_LISTEN_ADDR=0.0.0.0
ENV SERVER_LISTEN_PORT=8080
ENV SERVER_ASSET_PATH=/usr/share/ingress-default-backend

EXPOSE 8080

ENTRYPOINT ["/bin/server"]
