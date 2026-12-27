#!/bin/sh
set -eu
umask 077
: "${TINYBOX_GATEWAY_KEY:?missing deployment key}" "${TINYBOX_OWNER:?missing deployment UID hash}"
[ "${#TINYBOX_OWNER}" = 64 ] || exit 1
case "$TINYBOX_OWNER" in *[!a-f0-9]*) exit 1;; esac
unset TINYBOX_TOKEN TINYBOX_EXCHANGE
export TINYBOX_DATA="/lzcapp/var/tinybox/$TINYBOX_OWNER"
export TINYBOX_ADDR=127.0.0.1:8080 TINYBOX_GUEST=/lzcapp/pkg/content/guest
# Only use the platform's per-user document mount. If disabled there is no
# exchange mount, not a newly-created folder that only looks like cloud storage.
if [ -d /lzcapp/run/mnt/home ] && [ -w /lzcapp/run/mnt/home ]; then
  export TINYBOX_EXCHANGE=/lzcapp/run/mnt/home/TinyBox
fi
exec /lzcapp/pkg/content/tinybox
