#!/bin/sh
set -eu
umask 022
cd "$(dirname "$0")/.."

# Public upstream, pinned independently of the packaging repository's HEAD.
rev=2c62376cef39d5ce7ad1494f71697010340e4ab3
sha=014d9a81b763aa63aff0a2834b93ae0b881786dd5b771d088fae983c41abe2b9
src=${TINYBOX_SRC:-}
if [ -z "$src" ]; then
  if [ "${TINYBOX_PREBUILT:-0}" = 1 ]; then
    echo 'TINYBOX_PREBUILT requires TINYBOX_SRC.' >&2
    exit 1
  fi
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  curl -fsSL --retry 3 "https://codeload.github.com/ca-x/tinybox/tar.gz/$rev" -o "$tmp/upstream.tar.gz"
  echo "$sha  $tmp/upstream.tar.gz" | sha256sum -c -
  src="$tmp/src"
  mkdir "$src"
  tar -xzf "$tmp/upstream.tar.gz" -C "$src" --strip-components=1
fi
if [ ! -f "$src/go.mod" ]; then
  echo 'TINYBOX_SRC must point to the root of ca-x/tinybox.' >&2
  exit 1
fi
if [ "${TINYBOX_PREBUILT:-0}" = 1 ]; then
  make -C "$src" guest
else
  GOOS=linux GOARCH="${LAZYCAT_TARGET_ARCH:-amd64}" make -C "$src" build
fi
# Keep stale files out of the LPK when building over an old checkout.
rm -rf dist/content
mkdir -p dist/content/guest
install -m 755 "$src/bin/tinybox" dist/content/tinybox
install -m 755 scripts/start.sh dist/content/start.sh
install -m 644 "$src/guest/manifest.json" "$src/guest/config.json" "$src/guest/alpine.tar.gz" \
  "$src/guest/config-amd64.json" "$src/guest/alpine-amd64.tar.gz" dist/content/guest/
