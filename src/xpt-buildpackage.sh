#!/bin/sh

#shellcheck disable=SC2016

set -eu

# xpt-buildpackage: uses ebs(1), ecw(8), and a chroot template built with mkchroot(8) to build a package

[ "$(id -u)" -eq 0 ] || {
    echo "! run as root" >&2
    exit 1
}

HXS_VERSION="${HXS_VERSION:-living}"
HXS_ARCH="${HXS_ARCH:-$(uname -m)}"
TEMPLATE_TARBALL="${3:-${TEMPLATE_TARBALL:-"hxs.build-$HXS_ARCH-$HXS_VERSION.tar.zst"}}"
INSTALL_DEPS="${INSTALL_DEPS:-true}"
SCRATCH="${2:-${SCRATCH:-$(mktemp -d)}}"
FORMULA="${1:-${FORMULA:-./ebs.formula}}"
OUTDIR="${OUTDIR:-$(pwd)/out}"

cleanup() {
    for m in "$SCRATCH/out" "$SCRATCH/formula"; do
        if mountpoint -q "$m"; then
            umount "$m"
        fi
    done

    if grep -q " $SCRATCH" /proc/mounts; then
        echo "! mounts still active under '$SCRATCH', not deleting" >&2
        exit 1
    fi

    rm -rf "$SCRATCH"
}

trap cleanup EXIT HUP INT TERM

for cmd in ebs ecw bsdtar xpt; do
    command -v "$cmd" >/dev/null 2>&1 || {
        echo "! $cmd not found" >&2
        exit 1
    }
done

[ -f "$TEMPLATE_TARBALL" ] || {
    echo "! '$TEMPLATE_TARBALL' does not exist" >&2
    exit 1
}

[ -f "$FORMULA" ] || {
    echo "! '$FORMULA' does not exist" >&2
    exit 1
}

echo "> extracting '$TEMPLATE_TARBALL' in '$SCRATCH'"

bsdtar -xpf "$TEMPLATE_TARBALL" -C "$SCRATCH"

deps="$(ebs deps "$FORMULA")"
runtime="$(printf '%s\n' "$deps" | sed -n 's/^runtime: *//p')"
build="$(printf '%s\n' "$deps" | sed -n 's/^build: *//p')"
check="$(printf '%s\n' "$deps" | sed -n 's/^check: *//p')"

cp /etc/resolv.conf "$SCRATCH/etc/resolv.conf"

mkdir -p "$SCRATCH/formula" "$SCRATCH/out" "$OUTDIR"

mount --bind "$(dirname "$FORMULA")" "$SCRATCH/formula"
mount -o remount,ro,bind "$SCRATCH/formula"
mount --bind "$OUTDIR" "$SCRATCH/out"

echo "> updating xpt repositories"
ecw "$SCRATCH" /bin/sh -c "xpt sync"

[ "$INSTALL_DEPS" = "true" ] && {
    echo "> installing package runtime and build dependencies"

    for pkg in $runtime $build; do
        ecw "$SCRATCH" /bin/sh -c "xpt show $pkg >/dev/null 2>&1 || xpt install $pkg"
    done

    if [ "${EBS_SKIP_CHECK:-}" != "true" ]; then
        echo "> installing package check dependencies"
        for pkg in $check; do
            ecw "$SCRATCH" /bin/sh -c "xpt show $pkg || xpt install $pkg"
        done
    fi
}

ecw "$SCRATCH" /bin/sh -c 'cd /out && ebs build "/formula/$1"' sh "$(basename "$FORMULA")"
