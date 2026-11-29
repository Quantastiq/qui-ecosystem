set shell := ["bash", "-cu"]

bootstrap:
    @rustc --version && cargo --version && git --version
    @rustup target list --installed | grep -q wasm32-unknown-unknown || { echo "Install wasm target: rustup target add wasm32-unknown-unknown"; exit 1; }

status:
    git status --short --branch; for d in qui qui-components qui-charts; do echo "== $d =="; git -C "$d" status --short --branch; done

sync:
    @test -z "$(git status --porcelain)" || { echo "Master has changes; refusing sync"; exit 1; }
    @for d in qui qui-components qui-charts; do test -z "$(git -C "$d" status --porcelain)" || { echo "$d has changes; refusing sync"; exit 1; }; done
    @git submodule update --init --recursive

verify-submodules:
    @git submodule status --recursive; test "$(git ls-files -s | grep -c '^160000 ')" -eq 3

build: build-core build-components build-charts
build-core:
    cargo build --manifest-path qui/Cargo.toml --workspace
build-components:
    cargo build --manifest-path qui-components/Cargo.toml --workspace
build-charts:
    cargo build --manifest-path qui-charts/Cargo.toml --workspace
build-web:
    cargo check --manifest-path qui/Cargo.toml --workspace --target wasm32-unknown-unknown
    cargo check --manifest-path qui-components/Cargo.toml --workspace --target wasm32-unknown-unknown
    cargo check --manifest-path qui-charts/Cargo.toml --workspace --target wasm32-unknown-unknown

test:
    cargo test --manifest-path qui/Cargo.toml --workspace; cargo test --manifest-path qui-components/Cargo.toml --workspace; cargo test --manifest-path qui-charts/Cargo.toml --workspace
test-web:
    @echo "Compile-only scaffold check; browser runtime tests are not implemented"; just build-web
test-integration:
    @echo "Combined consumer test not implemented; no permanent fourth workspace is allowed"; exit 2

format:
    cargo fmt --manifest-path qui/Cargo.toml --all -- --check; cargo fmt --manifest-path qui-components/Cargo.toml --all -- --check; cargo fmt --manifest-path qui-charts/Cargo.toml --all -- --check
lint:
    cargo clippy --manifest-path qui/Cargo.toml --workspace --all-targets -- -D warnings; cargo clippy --manifest-path qui-components/Cargo.toml --workspace --all-targets -- -D warnings; cargo clippy --manifest-path qui-charts/Cargo.toml --workspace --all-targets -- -D warnings
check-dependencies:
    cargo metadata --manifest-path qui/Cargo.toml --format-version 1; cargo tree --manifest-path qui/Cargo.toml --duplicates; cargo tree --manifest-path qui/Cargo.toml -e features
    cargo metadata --manifest-path qui-components/Cargo.toml --format-version 1; cargo tree --manifest-path qui-components/Cargo.toml --duplicates; cargo tree --manifest-path qui-components/Cargo.toml -e features
    cargo metadata --manifest-path qui-charts/Cargo.toml --format-version 1; cargo tree --manifest-path qui-charts/Cargo.toml --duplicates; cargo tree --manifest-path qui-charts/Cargo.toml -e features
ci: format lint test build-web

gallery chart-gallery benchmark verify-release:
    @echo "Not implemented in Phase 0"; exit 2
gallery-web:
    @echo "Not implemented in Phase 0"; exit 2
chart-gallery-web:
    @echo "Not implemented in Phase 0"; exit 2
