#!/usr/bin/env bash
set -euo pipefail

echo "Building CYBERDUDEBIVASH ClawHunter™ Enterprise v1.0.0"

# Rust bridge (if used)
if [ -f "Cargo.toml" ]; then
    cargo build --release --target x86_64-unknown-linux-musl
fi

# Main Zig build — size-optimized, stripped
zig build \
    -Doptimize=ReleaseSmall \
    -Dtarget=x86_64-linux-musl \
    --summary all

# Strip even more aggressively
if [ -f "zig-out/bin/cyberdudebivash-clawhunter" ]; then
    strip --strip-all zig-out/bin/cyberdudebivash-clawhunter
    ls -lh zig-out/bin/cyberdudebivash-clawhunter
fi

echo "Build complete. Binary ready for distribution."