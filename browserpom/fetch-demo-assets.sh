#!/bin/sh
set -eu

destination=${1:-"$(dirname "$0")/vendor"}
downloads=$(mktemp -d)
trap 'rm -- "$downloads"/ix*.tgz 2>/dev/null || :; rmdir "$downloads"' EXIT

for version in 4.0.0 5.1.0; do
  curl -fsSL --retry 3 "https://registry.npmjs.org/@siemens/ix/-/ix-$version.tgz" -o "$downloads/ix-$version.tgz"
done
curl -fsSL --retry 3 https://registry.npmjs.org/@siemens/ix-icons/-/ix-icons-3.4.0.tgz -o "$downloads/ix-icons.tgz"

(
  cd "$downloads"
  sha256sum -c <<'CHECKSUMS'
0aeea19508dedb99b5c18c680371acd3c77e29bf10021ded8a6d5d596a49774d  ix-4.0.0.tgz
07f7a370b1c7738b17060def08183da13f4bfd05e64641869afa411c2939bb3b  ix-5.1.0.tgz
f7deddd16475baf866e26700515ca62e77b4208b024e4a16a2f32828125e0acf  ix-icons.tgz
CHECKSUMS
)

for version in 4.0.0 5.1.0; do
  mkdir -p "$destination/siemens-ix-$version"
  tar -xzf "$downloads/ix-$version.tgz" -C "$destination/siemens-ix-$version" --strip-components=1 \
    package/dist/siemens-ix package/LICENSE package/READMEOSS.html
done

mkdir -p "$destination/siemens-ix-icons"
tar -xzf "$downloads/ix-icons.tgz" -C "$destination/siemens-ix-icons" --strip-components=1 \
  package/dist/ix-icons package/LICENSE.md package/READMEOSS.html
