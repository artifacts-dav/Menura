#!/bin/sh
# Installs what is needed to build Menura on Ubuntu 24.04 / Debian (x86_64).
#
#   sudo sh tools/install-deps.sh
#
# tools/Dockerfile uses it too. Blood only lets a downloaded package (pkg/ui)
# include headers from system paths, so they have to be in
# /usr/include and /usr/local/include, not in a project folder.
set -eu

WGPU_VERSION=v29.0.1.1
WGPU_SHA256=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a

[ "$(id -u)" = 0 ] || { echo "install-deps: run it as root" >&2; exit 1; }
[ "$(uname -sm)" = "Linux x86_64" ] || { echo "install-deps: Linux x86_64 only" >&2; exit 1; }

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates curl unzip git clang-19 lld-19 libc6-dev \
    libasound2-dev libvorbis-dev \
    libwayland-dev libxcb1-dev libxcb-randr0-dev libxkbcommon-dev \
    libharfbuzz-dev libfontconfig-dev libfreetype-dev libdbus-1-dev

if [ ! -f /usr/local/lib/libwgpu_native.so ]; then
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    curl -fsSL -o "$tmp/wgpu.zip" \
        "https://github.com/gfx-rs/wgpu-native/releases/download/$WGPU_VERSION/wgpu-linux-x86_64-release.zip"
    echo "$WGPU_SHA256  $tmp/wgpu.zip" | sha256sum -c -
    unzip -q "$tmp/wgpu.zip" -d "$tmp/wgpu"
    mkdir -p /usr/local/include /usr/local/lib
    cp -r "$tmp/wgpu/include/webgpu" /usr/local/include/
    install -m 0755 "$tmp/wgpu/lib/libwgpu_native.so" /usr/local/lib/
    ldconfig
fi
