#!/usr/bin/env bash
# Points Formula/maple.rb at a Maple release: every platform URL moves to the tag and
# every sha256 to the hash of that bundle. Exits 3 (formula untouched) while any of the
# four bundles is missing from the release, so a later run picks the tag up once the
# slow runner has published it.
#
# Usage: scripts/bump.sh v1.2.3
# Needs gh (authenticated), curl, and sha256sum or shasum.
set -euo pipefail

tag="${1:?usage: scripts/bump.sh vX.Y.Z}"
repo="MapleTechLabs/maple"
formula="$(cd "$(dirname "$0")/.." && pwd)/Formula/maple.rb"
targets=(aarch64-apple-darwin x86_64-apple-darwin aarch64-unknown-linux-gnu x86_64-unknown-linux-gnu)

[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "error: '$tag' is not a stable vX.Y.Z tag" >&2; exit 1; }

sha256() {
	if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{ print $1 }'; else shasum -a 256 "$1" | awk '{ print $1 }'; fi
}

uploaded="$(gh release view "$tag" --repo "$repo" --json assets --jq '.assets[] | select(.state == "uploaded") | .name')"
for target in "${targets[@]}"; do
	for suffix in .tar.gz .tar.gz.sha256; do
		if ! grep -Fqx "maple-${tag}-${target}${suffix}" <<<"$uploaded"; then
			echo "maple-${tag}-${target}${suffix} is not on release ${tag} yet." >&2
			exit 3
		fi
	done
done

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Each hash is taken from the downloaded bundle, must match the release's own .sha256
# file, and the bundle must carry the build-provenance attestation of Maple's release
# workflow, so the formula never pins a file that release did not build.
sed_args=()
for target in "${targets[@]}"; do
	name="maple-${tag}-${target}.tar.gz"
	base="https://github.com/${repo}/releases/download/${tag}/${name}"
	curl -fsSL --retry 3 "$base" -o "$tmp/$name"
	curl -fsSL --retry 3 "${base}.sha256" -o "$tmp/$name.sha256"
	hash="$(sha256 "$tmp/$name")"
	published="$(awk 'NR == 1 { print $1 }' "$tmp/$name.sha256")"
	if [ "$hash" != "$published" ]; then
		echo "error: $name hashes to $hash but the release's .sha256 says $published" >&2
		exit 1
	fi
	gh attestation verify "$tmp/$name" --repo "$repo" \
		--signer-workflow "${repo}/.github/workflows/local-binary-release.yml" >/dev/null
	rm -f "$tmp/$name"
	echo "$name $hash" | tee -a "$tmp/hashes"
	# The sha256 line follows its url line, so match the url and rewrite the next line.
	sed_args+=(-e "\\#/maple-v[^/]*-${target}\\.tar\\.gz\"#{n;s/sha256 \"[0-9a-f]*\"/sha256 \"${hash}\"/;}")
done

# The url rewrite runs first: the sha256 rules print their url line early with `n`.
sed -E -e "s#releases/download/v[^/]+/maple-v[^-]+-#releases/download/${tag}/maple-${tag}-#" \
	"${sed_args[@]}" "$formula" >"$tmp/maple.rb"

# Every target must have moved; a formula shape this script does not expect fails here,
# before the formula is touched.
for target in "${targets[@]}"; do
	name="maple-${tag}-${target}.tar.gz"
	hash="$(awk -v n="$name" '$1 == n { print $2 }' "$tmp/hashes")"
	grep -A1 -F "releases/download/${tag}/${name}\"" "$tmp/maple.rb" | grep -Fq "sha256 \"${hash}\"" \
		|| { echo "error: the formula has no ${target} url and sha256 for ${tag}" >&2; exit 1; }
done
mv "$tmp/maple.rb" "$formula"
