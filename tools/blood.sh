#!/bin/sh
# Runs `blood` with the native dependencies available.
#
#   tools/blood.sh check | test | build --dev -o bin/menura | ...
#
# Uses the system if it already has the headers (tools/install-deps.sh); otherwise, a
# container with them. MENURA_NATIVE=1 / MENURA_NATIVE=0 forces the choice.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
blood_home=${BLOOD_HOME:-$HOME/.blood}
[ -x "$blood_home/bin/blood" ] || { echo "blood.sh: can't find $blood_home/bin/blood" >&2; exit 1; }

native=${MENURA_NATIVE:-}
if [ -z "$native" ]; then
    if [ -f /usr/local/include/webgpu/webgpu.h ] && [ -f /usr/include/alsa/asoundlib.h ]; then
        native=1
    else
        native=0
    fi
fi
if [ "$native" = 1 ]; then
    cd "$root"
    BLOOD_CC=${BLOOD_CC:-clang-19} exec "$blood_home/bin/blood" "$@"
fi

image=menura-build:$(cat "$root/tools/Dockerfile" "$root/tools/install-deps.sh" | sha256sum | cut -c1-12)
docker image inspect "$image" >/dev/null 2>&1 || {
    echo "blood.sh: preparing the build image (first time only)" >&2
    docker build -q -t "$image" "$root/tools" >&2
}
mkdir -p "$HOME/.cache/blood"
# The program needs wgpu-native at run time, and it isn't installed outside the container.
if [ "${1:-}" = build ] && [ ! -e "$root/bin/libwgpu_native.so" ]; then
    mkdir -p "$root/bin"
    docker run --rm "$image" cat /usr/local/lib/libwgpu_native.so > "$root/bin/libwgpu_native.so.tmp"
    mv "$root/bin/libwgpu_native.so.tmp" "$root/bin/libwgpu_native.so"
fi
# Same paths and user as outside, to share the Blood cache.
exec docker run --rm --init --user "$(id -u):$(id -g)" \
    -e HOME="$HOME" -e PATH="$blood_home/bin:/usr/local/bin:/usr/bin:/bin" \
    -v "$blood_home:$blood_home:ro" -v "$HOME/.cache/blood:$HOME/.cache/blood" \
    -v "$root:$root" -w "$root" "$image" blood "$@"
