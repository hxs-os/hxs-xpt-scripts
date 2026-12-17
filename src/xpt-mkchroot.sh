#!/bin/sh

set -eu

# xpt-mkchroot: creates an HxS chroot to build packages, and saves it in a tarball

HXS_VERSION="${HXS_VERSION:-living}"
HXS_ARCH="${HXS_ARCH:-$(uname -m)}"
STAGING_DIR="$(mktemp -d)"
OUTPUT_FILE="${OUTPUT_FILE:-hxs.build-$HXS_ARCH-$HXS_VERSION.tar.zst}"
SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-0}"

trap 'rm -rf "$STAGING_DIR"' EXIT HUP INT TERM

[ "$(id -u)" -eq 0 ] || {
    echo "! run as root" >&2
    exit 1
}

for cmd in xpt hxsbootstrap bsdtar; do
    command -v "$cmd" >/dev/null 2>&1 || {
        echo "! $cmd not found" >&2
        exit 1
    }
done

echo "> bootstrapping with hxsbootstrap"
hxsbootstrap -x -d "$STAGING_DIR" -s gnu -v "$HXS_VERSION" -a "$HXS_ARCH"

ln -sf bash "$STAGING_DIR/bin/sh"

echo "> refreshing xpt repositories"

echo "https://main.hxs.juanvel400.com/archive/$HXS_VERSION/$HXS_ARCH" >"$STAGING_DIR/etc/xpt.d/index"
xpt -d "$STAGING_DIR" -s

echo "> installing base-devel"

# xpt screams about hard-links when cwd is not the root
(
    cd "$STAGING_DIR"
    xpt -d "$STAGING_DIR" -in base-devel

    if [ -n "${INSTALL_EXTRA:-}" ]; then
        echo "> installing base-devel-extra"
        xpt -d "$STAGING_DIR" -in base-devel-extra
    fi
)

echo "> cleaning up"

rm -rf "$STAGING_DIR/var/cache/xpt.packages" \
    "$STAGING_DIR/var/cache/hxsbootstrap"

echo "> creating '$OUTPUT_FILE'"
bsdtar --mtime "@$SOURCE_DATE_EPOCH" \
    --zstd --numeric-owner \
    -cf "$OUTPUT_FILE" -C "$STAGING_DIR" .

echo "> done"
