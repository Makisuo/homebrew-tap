# Homebrew Tap for Maple

Install Maple with Homebrew:

```sh
brew install Makisuo/tap/maple
```

Upgrade Maple with Homebrew:

```sh
brew upgrade maple
```

Uninstall Maple:

```sh
brew uninstall maple
```

This tap packages Maple's GitHub release bundles. Each bundle contains the
`maple` executable and its sibling `libchdb.so`; the formula keeps both files
together in `libexec` and exposes a wrapper at `bin/maple`.

`maple update` is intentionally blocked for Homebrew installs. Use
`brew upgrade maple` so Homebrew owns installed versions and receipts.

## Platform Support

- macOS Apple Silicon and Intel
- Linux x86_64 and arm64

## Release Bumps

The `Bump` workflow checks Maple's releases every two hours and moves
`Formula/maple.rb` to the newest stable `vX.Y.Z` release once all four platform
bundles are published. Each bundle's hash must match the release's `.sha256`
file and carry the build-provenance attestation of Maple's release workflow.
The bump installs and tests the formula on Linux before it lands on `main`, then
starts the full CI matrix.

To pin a release by hand, run the workflow with a `tag`, or locally:

```sh
scripts/bump.sh v1.2.3
brew audit --formula maple
brew reinstall maple
brew test maple
```
