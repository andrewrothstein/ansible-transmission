#!/usr/bin/env sh
set -e
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
MIRROR=https://github.com/transmission/transmission/releases/download

dl_ver()
{
    local ver=$1
    local file=transmission-${ver}.tar.xz
    # https://github.com/transmission/transmission/releases/download/4.0.4/transmission-4.0.4.tar.xz
    local url=$MIRROR/${ver}/$file
    local lfile=$DIR/$file
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"
    local sum
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'
    then
        echo "bad checksum for $url: '$sum'" >&2
        exit 1
    fi
    printf "  # %s\n" "$url"
    printf "  '%s': sha256:%s\n" "$ver" "$sum"
}

for v in "${@:-4.1.4}"; do
    dl_ver "$v"
done
