default:
    @just --list

# Ensure VERSION file matches cli.Version constant
check-version:
    make check-version

# Build the binary to bin/elgit
build:
    make build

# Build optimized release binary
build-release:
    make build-release

# Format Go code
fmt:
    make fmt

# Run go vet
vet:
    make vet

# Run golangci-lint
lint:
    make lint

# Run tests
test:
    make test

# Run full checks (fmt, vet, lint, test, build)
check:
    make check

# Local CI verification gate
ci: check-version check

# Cross-build all release binaries into dist/
release-build:
    ./scripts/build-release.sh

# Sign darwin release binaries in dist/ (Developer ID; DIST_DIR=... just release-sign)
release-sign:
    ./scripts/sign-release.sh

# Notarize the universal zip and regenerate checksums (DIST_DIR=... just notarize-release)
notarize-release:
    ./scripts/notarize-release.sh

# Full local darwin release pipeline: cross-build, sign, notarize
release-darwin: release-build release-sign notarize-release
