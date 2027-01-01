#!/usr/bin/env bash
# Puts the mushaf fonts in assets/mushaf_fonts: one colour font per page, and
# the one for single ayahs. They are not kept in this repository: 67 MB, and
# their tajweed colours may be given away but not sold or printed.
set -euo pipefail
version=6.0.3
sum=8e040df9f68979ff3b5b231c378cae8e148c6aeecfa70c486881c55add65cd9a
cd "$(dirname "$0")/../.."
out=assets/mushaf_fonts
if [ "$(cat "$out/version.txt" 2>/dev/null)" = "$version" ]; then exit 0; fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
curl -fsSL --retry 4 --retry-all-errors -o "$work/fonts.tar.gz" \
  "https://pub.dev/api/archives/quran_library-$version.tar.gz"
echo "$sum  $work/fonts.tar.gz" | sha256sum -c - >/dev/null
tar -xzf "$work/fonts.tar.gz" -C "$work" assets/fonts

mkdir -p "$out"
for file in "$work"/assets/fonts/quran_fonts_qfc4/QCF4*_COLOR-Regular.ttf.gz; do
  page=$(basename "$file" | cut -c5-7)
  cp "$file" "$out/p$page.ttf.gz"
done
cp "$work/assets/fonts/UthmanicHafs_V20.ttf" "$out/UthmanicHafs.ttf"
count=$(ls "$out"/p*.ttf.gz | wc -l)
if [ "$count" -ne 604 ]; then echo "Only $count page fonts" >&2; exit 1; fi
echo "$version" > "$out/version.txt"
