#!/bin/sh

set -eu

# xpt-mkset: create a set file from a protoset

PROTOSET="${1:-./protoset}"

[ -f "$PROTOSET" ] || {
    echo "! '$PROTOSET' not found" >&2
    exit 1
}

for pkg in $(cat $PROTOSET); do
    checksum="$(sha256sum "$pkg" | awk '{ print $1 }')"
    manifest="$(tar -xOf "$pkg" ./xpt.manifest)"
    name="$(printf '%s' "$manifest" | sed -n 's/^name=//p')"
    version="$(printf '%s' "$manifest" | sed -n 's/^version=//p')"
    echo "$name $version $checksum"
done
