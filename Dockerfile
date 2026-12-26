FROM rust:1.100-trixie AS builder
WORKDIR /app

# Downstream Dockerfiles can reuse the release artifacts in this directory.
ENV CARGO_TARGET_DIR=/app/target \
    CARGO_BUILD_JOBS=1 \
    CARGO_INCREMENTAL=0

COPY Cargo.toml Cargo.lock ./
COPY src/lib.rs ./src/lib.rs
RUN cargo build --locked --release --lib \
    && cargo clean --locked --release -p laravel-builder \
    && rm src/lib.rs Cargo.toml Cargo.lock \
    && rmdir src
