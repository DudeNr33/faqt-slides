#!/bin/sh
set -eu

destination=${1:-"$(dirname "$0")/vendor"}
downloads=$(mktemp -d)
trap 'rm -- "$downloads"/ix*.tgz 2>/dev/null || :; rmdir "$downloads"' EXIT

curl -fsSL --retry 3 https://registry.npmjs.org/@siemens/ix/-/ix-6.0.0.tgz -o "$downloads/ix.tgz"
curl -fsSL --retry 3 https://registry.npmjs.org/@siemens/ix-icons/-/ix-icons-4.0.0.tgz -o "$downloads/ix-icons.tgz"

(
  cd "$downloads"
  sha256sum -c <<'CHECKSUMS'
0b61e12b98122ff628c7938e00391b8952717b935693e8741b89ebe024f12141  ix.tgz
da989450484af5f23f6173906d21baf835c7ae9be46b00c3d805af0d0618bee5  ix-icons.tgz
CHECKSUMS
)

mkdir -p "$destination/siemens-ix" "$destination/siemens-ix-icons"
tar -xzf "$downloads/ix.tgz" -C "$destination/siemens-ix" --strip-components=1 \
  package/dist/siemens-ix package/LICENSE package/READMEOSS.html
tar -xzf "$downloads/ix-icons.tgz" -C "$destination/siemens-ix-icons" --strip-components=1 \
  package/dist/ix-icons package/LICENSE.md package/READMEOSS.html
