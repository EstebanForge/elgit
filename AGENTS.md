# AGENTS.md

## Build & Test (`just` recipes)

- List recipes: `just`
- Build: `just build` (outputs `bin/elgit`)
- Format: `just fmt`, Vet: `just vet`, Lint: `just lint`
- Test: `just test`; Full check / Local CI: `just check` or `just ci` (`check-version` + fmt/vet/lint/test/build)
- Cross-build all release binaries: `just release-build` (outputs `dist/`)

## Versioning

- `VERSION` file and `internal/cli/root.go`'s `var Version` must match the release tag; `just ci` gates the match (`check-version`).
- Bump both together with the CHANGELOG entry in a `chore(release): X.Y.Z` commit.
- Tags are bare semver, no `v` prefix.

## Commits

Conventional Commits, imperative, no trailing period: `feat:`, `fix:`, `chore(release): X.Y.Z`. Short WHY-first body. No AI attribution or sign-offs.

## macOS Signing & Notarization (local release pipeline)

- Release layout: zips only. `elgit-macos-universal.zip` is the Apple-notary-submitted artifact and ships byte-identical; `elgit-darwin-{arm64,amd64}-<VERSION>.zip` and `elgit-linux-{amd64,arm64}-<VERSION>.zip` are the installer-facing versioned zips; `elgit-linux-{amd64,arm64}.zip` are the unversioned Homebrew-facing zips and carry the plain `elgit` binary name. `checksums.txt` regenerates after notarization.
- Keys live in the shared folder `~/Dev/Sign-Keys-Certs/xyz-actitud/` (`developer-id-application.p12`, `p12-password`, `asc-api-key.json`), never in the repo; every personal CLI repo signs from this folder. Signing identifier is `xyz.actitud.elgit`, team `CHA7PJT9X2`; cert expires 2028-01-07.
- Local flow: `just release-darwin` (cross-build, Developer ID sign the slices, lipo merge + re-sign, package zips, notary submit/wait/verdict, checksums). Publish with `gh release create <tag> dist/*.zip dist/checksums.txt --generate-notes`, then dispatch the tap bot with `-f ext=zip`.
- rcodesign traps: the p12 must be the `-legacy` export; `--p12-password-file` reads raw bytes with no trailing newline; lipo invalidates slice signatures so the merged fat gets re-signed; notary verdicts print lowercase (`accepted`) and `notary-list` flakes on the same network path as the submit call, so the script falls back to the `notary-log` JSON verdict.
- Mac-side verification (ATTD-ZenX): `scp` the universal zip, unzip, `xattr -w com.apple.quarantine elgit`, then `spctl -a -t exec -vv ./elgit` must say `accepted` with `source=Notarized Developer ID`. Bare executables cannot be stapled; Gatekeeper validates online.
