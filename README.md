# Laravel Rust Docker

A reusable Docker builder for [Laravel for Rust 0.6.0](https://docs.rs/laravel-rust/0.6.0/laravel/).
It compiles the framework and its dependencies in release mode with Rust 1.100 on Debian Trixie.
The default Inertia and MiniJinja features are enabled along with PostgreSQL, Redis, and SQS.

## Build the local image

From this repository, run

```sh
docker build -t laravel-rust-builder:0.6.0 .
```

The image retains the Cargo registry and compiled dependencies in the builder.
It removes the temporary library and its manifests so your application supplies its own.

## Use the builder

In a separate application repository, exclude `target/`, credentials, and environment files
from the Docker build context. Use the local image in your build stage.

```dockerfile
FROM laravel-rust-builder:0.6.0 AS build
WORKDIR /app
COPY . .
RUN cargo build --locked --release
```

Copy your compiled binary and required runtime assets into your own final stage.
The compiled binary is under `/app/target/release/`. The example assumes a single Rust
application with its own committed Cargo.lock and no separate frontend build step.

## Cache compatibility

Cargo reuses artifacts when the target architecture, compiler, dependency versions,
features, build profile, and flags match. An application with a different dependency
graph may recompile some crates. Use `cargo build --locked --release -v` in the
application build to see which crates Cargo reports as fresh.

The builder defaults to one Cargo job. Set memory limits on the build host separately.
Compiling and linking the application still require memory.
