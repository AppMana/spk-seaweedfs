#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
CROSS_MAKEFILE="$ROOT/cross/seaweedfs/Makefile"
DIGESTS="$ROOT/cross/seaweedfs/digests"

expected_version=4.57-appmana.1
expected_commit=d6111198b897723cc4fa311a1e1de7aa1fb7e91b
expected_go_fuse_commit=7114a9ea6aeb9e6360aa05333f531be36bf36248

value() {
  sed -n "s/^$1[[:space:]]*=[[:space:]]*//p" "$CROSS_MAKEFILE"
}

[ "$(value PKG_VERS)" = "$expected_version" ] || {
  echo "bundled weed must be $expected_version" >&2
  exit 1
}
[ "$(value PKG_COMMIT)" = "$expected_commit" ] || {
  echo "bundled weed must come from AppMana commit $expected_commit" >&2
  exit 1
}
[ "$(value PKG_DIST_SITE)" = "https://github.com/AppMana/forks-seaweedfs/archive" ] || {
  echo "bundled weed must come from the AppMana fork" >&2
  exit 1
}
[ "$(value GO_FUSE_COMMIT)" = "$expected_go_fuse_commit" ] || {
  echo "bundled weed must pin its AppMana go-fuse sibling" >&2
  exit 1
}
[ -n "$(value GO_FUSE_SHA256)" ] || {
  echo "bundled go-fuse archive must have a SHA-256 digest" >&2
  exit 1
}
grep -q "^seaweedfs-$expected_version.tar.gz SHA256 " "$DIGESTS" || {
  echo "missing digest for bundled weed $expected_version" >&2
  exit 1
}

echo "package source contract passed"
