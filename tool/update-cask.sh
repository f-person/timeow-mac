#!/usr/bin/env bash
# Points Casks/timeow.rb at a release: tool/update-cask.sh <version> [path to the released dmg]
set -euo pipefail

version="${1:?usage: tool/update-cask.sh <version> [path to the released dmg]}"
version="${version#v}"
cask_file="$(cd "$(dirname "$0")/.." && pwd)/Casks/timeow.rb"

if [ $# -ge 2 ]; then
  checksum="$(shasum -a 256 "$2" | cut -d ' ' -f 1)"
else
  release_url="https://github.com/f-person/timeow-mac/releases/download/v${version}/Timeow.dmg"
  downloaded_dmg="$(mktemp)"
  trap 'rm -f "$downloaded_dmg"' EXIT
  curl --fail --silent --show-error --location --output "$downloaded_dmg" "$release_url"
  checksum="$(shasum -a 256 "$downloaded_dmg" | cut -d ' ' -f 1)"
fi

sed -i.bak \
  -e "s/^  version \".*\"/  version \"${version}\"/" \
  -e "s/^  sha256 \".*\"/  sha256 \"${checksum}\"/" \
  "$cask_file"
rm -f "${cask_file}.bak"

echo "timeow ${version} ${checksum}"
