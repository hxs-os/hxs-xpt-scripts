#!/bin/sh

set -eu

# simple script to build a dist tarball
# run from project root

VERSION="$(cat VERSION)"

if [ -z "$VERSION" ]; then
    echo "! empty VERSION" >&2
    exit 1
fi

DISTDIR="${1:-"hxs-xpt-scripts-$VERSION"}"
DISTFILE="${2:-$DISTDIR.tar.xz}"

mkdir -p "$DISTDIR"

trap 'rm -rf "$DISTDIR"' 0
trap 'exit 1' HUP INT TERM

cp -R CHANGELOG.md CONTRIBUTING.md README.md \
    VERSION LICENSE Makefile \
    src scripts doc \
    "$DISTDIR"

tar -cJf "$DISTFILE" "$DISTDIR/"
sha256sum "$DISTFILE" >"$DISTFILE.sha256"

rm -rf "$DISTDIR"
