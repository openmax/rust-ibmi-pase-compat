#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
COMPAT="$ROOT/ibm-compat-1.94.1"
RPM=rust-1.94.1-1.src.rpm
URL=https://public.dhe.ibm.com/software/ibmi/products/pase/rpms/repo-base-7.5/src/$RPM
SHA=09db6849867402d3e2d8dfecb98d46788f8d4ed1607386c8e722fadb54e863f3
for cmd in rustc cargo rpm curl tar gzip git sha256sum mktemp; do command -v "$cmd" >/dev/null; done
rustc -vV | grep -Fx 'host: powerpc64-ibm-os400-pase'
rustc -vV | grep -Fx 'release: 1.94.1'
if [ "$(id -u)" = 0 ]; then echo 'Use a non-privileged profile.' >&2; exit 1; fi
mkdir -p "$COMPAT" "$ROOT/ibm-source"
CACHE="$ROOT/ibm-source/$RPM"
if [ ! -f "$CACHE" ]; then
  curl -fL "$URL" -o "$CACHE.part"
  printf '%s  %s\n' "$SHA" "$CACHE.part" | sha256sum -c -
  mv "$CACHE.part" "$CACHE"
fi
printf '%s  %s\n' "$SHA" "$CACHE" | sha256sum -c -
rpm -K "$CACHE"
if [ -e "$COMPAT/crate-patches" ]; then
  if [ -f "$COMPAT/crate-patches/.prepared-sha256" ] && [ "$(cat "$COMPAT/crate-patches/.prepared-sha256")" = "$SHA" ]; then
    echo 'Already prepared; existing files not changed. Marker does not verify subsequent edits.'; exit 0
  fi
  echo 'Existing unrecognized crate-patches; refusing to overwrite.' >&2; exit 1
fi
TMP=$(mktemp -d "$COMPAT/.prepare.XXXXXX")
trap 'rm -rf "$TMP"' EXIT
TOP="$TMP/rpmbuild"
mkdir -p "$TOP"/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS} "$TMP/crate-patches"
rpm -ivh --define "_topdir $TOP" --define "_sourcedir $TOP/SOURCES" --define "_specdir $TOP/SPECS" "$CACHE"
cd "$TMP"
for crate in libc-0.2.189 mio-1.1.1 rustix-1.1.4 errno-0.3.14; do
  tar -xf "$TOP/SOURCES/$crate.crate" -C crate-patches
  git apply --check "$TOP/SOURCES/rust-$crate.patch"
  git apply "$TOP/SOURCES/rust-$crate.patch"
done
tar -xf "$TOP/SOURCES/signal-hook-0.3.18.crate" -C crate-patches
for patch in "$COMPAT"/local-patches/*.patch; do
  git apply --recount --check "$patch"
  git apply --recount "$patch"
done
printf '%s\n' "$SHA" > crate-patches/.prepared-sha256
mv crate-patches "$COMPAT/crate-patches"
echo 'Prepared successfully.'
