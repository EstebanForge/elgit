#!/usr/bin/env bash
# Cross-build all release binaries into dist/ (pure Go; CGO off).
set -euo pipefail
cd "$(dirname "$0")/.."

DIST_DIR="${DIST_DIR:-dist}"
mkdir -p "${DIST_DIR}"

for target in darwin/arm64 darwin/amd64 linux/amd64 linux/arm64; do
	os=${target%/*}
	arch=${target#*/}
	echo "== build elgit-${os}-${arch}"
	CGO_ENABLED=0 GOOS=${os} GOARCH=${arch} \
		go build -ldflags "-s -w" -trimpath -o "${DIST_DIR}/elgit-${os}-${arch}" ./cmd/elgit
done
chmod +x "${DIST_DIR}"/elgit-*
