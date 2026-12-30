#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
COMPAT="$ROOT/ibm-compat-1.94.1"
DEST="$COMPAT/crate-patches"

RPM=rust-1.94.1-1.src.rpm
URL=https://public.dhe.ibm.com/software/ibmi/products/pase/rpms/repo-base-7.5/src/$RPM
SHA=09db6849867402d3e2d8dfecb98d46788f8d4ed1607386c8e722fadb54e863f3

FORMAT=2

die() {
    echo "ERROR: $*" >&2
    exit 1
}

for cmd in rustc cargo rpm curl tar gzip git sha256sum \
           mktemp find sort xargs cmp mv cp rm mkdir rmdir id
do
    command -v "$cmd" >/dev/null ||
        die "Required command not found: $cmd"
done

rustc -vV | grep -Fx 'host: powerpc64-ibm-os400-pase'
rustc -vV | grep -Fx 'release: 1.94.1'

[ "$(id -u)" != 0 ] ||
    die "Use a non-privileged profile."

# Prevent inherited Git settings from redirecting patch operations.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR
unset GIT_PREFIX GIT_CEILING_DIRECTORIES
unset GIT_DISCOVERY_ACROSS_FILESYSTEM

export LC_ALL=C

mkdir -p "$COMPAT" "$ROOT/ibm-source"

LOCK="$COMPAT/.prepare.lock"
TMP=""
STAGE=""

if ! mkdir "$LOCK"; then
    die "Preparation already running or stale lock: $LOCK"
fi

cleanup() {
    local rc=$?

    trap - EXIT
    cd / || exit 1

    if [ -n "$TMP" ]; then
        rm -rf "$TMP" || rc=1
    fi

    if [ -n "$STAGE" ]; then
        rm -rf "$STAGE" || rc=1
    fi

    rmdir "$LOCK" || rc=1

    exit "$rc"
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

CACHE="$ROOT/ibm-source/$RPM"

if [ ! -f "$CACHE" ]; then
    curl -fL "$URL" -o "$CACHE.part"
    printf '%s  %s\n' "$SHA" "$CACHE.part" | sha256sum -c -
    mv "$CACHE.part" "$CACHE"
fi

printf '%s  %s\n' "$SHA" "$CACHE" | sha256sum -c -
rpm -K "$CACHE"

LOCAL_PATCHES=(
    rust-rustix-1.1.4-pase-termios.patch
    rust-signal-hook-0.3.18-pase.patch
)

IBM_CRATES=(
    libc-0.2.189
    mio-1.1.1
    rustix-1.1.4
    errno-0.3.14
)

for patch in "${LOCAL_PATCHES[@]}"; do
    [ -f "$COMPAT/local-patches/$patch" ] ||
        die "Missing local patch: $patch"
done

# Fingerprint of all preparation inputs.
fingerprint() {
    (
        cd "$ROOT"

        printf 'format=%s\n' "$FORMAT"
        printf 'rpm-sha256=%s\n' "$SHA"

        sha256sum scripts/prepare-crates.sh

        for patch in "${LOCAL_PATCHES[@]}"; do
            sha256sum \
                "ibm-compat-1.94.1/local-patches/$patch"
        done
    )
}

validate_tree() {
    local tree="$1"
    local unexpected

    [ -d "$tree" ] && [ ! -L "$tree" ] ||
        die "Invalid crate directory: $tree"

    unexpected=$(find "$tree" ! -type f ! -type d -print) ||
        die "Unable to inspect crate directory: $tree"

    if [ -n "$unexpected" ]; then
        printf '%s\n' "$unexpected" >&2
        die "Unexpected symbolic links or special files."
    fi
}

# Generate a deterministic manifest of all crate files.
generate_manifest() {
    validate_tree "$1"

    (
        cd "$1"

        find . -type f \
            ! -path './.prepared-sha256' \
            ! -path './.prepared-inputs' \
            ! -path './.prepared-files.sha256' \
            -print |
            sort |
            while IFS= read -r file; do
                sha256sum "$file"
            done
    )
}

# Temporary workspace must be outside any Git repository.
TMP=$(mktemp -d "${TMPDIR:-/tmp}/rust-ibmi-prepare.XXXXXX")

cd "$TMP"

if git rev-parse --git-dir >/dev/null 2>&1; then
    die "Temporary directory belongs to a Git repository."
fi

echo "Isolated preparation directory: $TMP"

fingerprint > "$TMP/expected-inputs"

# Validate an existing preparation without modifying it.
if [ -e "$DEST" ] || [ -L "$DEST" ]; then

    validate_tree "$DEST"

    [ -d "$DEST" ] ||
        die "Existing crate-patches is not a directory."

    for marker in \
        .prepared-sha256 \
        .prepared-inputs \
        .prepared-files.sha256
    do
        [ -f "$DEST/$marker" ] ||
            die "Legacy or incomplete preparation. Existing files preserved."
    done

    [ "$(cat "$DEST/.prepared-sha256")" = "$SHA" ] ||
        die "Source RPM fingerprint mismatch."

    cmp "$TMP/expected-inputs" "$DEST/.prepared-inputs" ||
        die "Preparation inputs changed. Existing files preserved."

    generate_manifest "$DEST" > "$TMP/current-files.sha256"

    cmp "$TMP/current-files.sha256" \
        "$DEST/.prepared-files.sha256" ||
        die "Crate integrity verification failed. Existing files preserved."

    echo "Already prepared; integrity verified."
    exit 0
fi

TOP="$TMP/rpmbuild"

mkdir -p "$TOP"/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS}
mkdir -p "$TMP/crate-patches"

rpm -ivh \
    --define "_topdir $TOP" \
    --define "_sourcedir $TOP/SOURCES" \
    --define "_specdir $TOP/SPECS" \
    "$CACHE"

cd "$TMP"

apply_patch() {
    local patch_file="$1"
    shift

    echo
    echo "Applying: $patch_file"

    git apply "$@" --verbose --check "$patch_file"
    git apply "$@" --verbose "$patch_file"

    echo "Verifying reverse application:"
    git apply "$@" --verbose --reverse --check "$patch_file"
}

# Extract and patch IBM crates.
for crate in "${IBM_CRATES[@]}"; do

    echo
    echo "Preparing IBM crate: $crate"

    tar -xf "$TOP/SOURCES/$crate.crate" -C crate-patches

    apply_patch "$TOP/SOURCES/rust-$crate.patch"

done

# Extract signal-hook.
tar -xf "$TOP/SOURCES/signal-hook-0.3.18.crate" \
    -C crate-patches

# Apply local PASE compatibility patches.
for patch in "${LOCAL_PATCHES[@]}"; do

    apply_patch "$COMPAT/local-patches/$patch" --recount

done

# Verify the expected crate directories.
for crate in "${IBM_CRATES[@]}" signal-hook-0.3.18; do
    [ -f "$TMP/crate-patches/$crate/Cargo.toml" ] ||
        die "Missing prepared crate: $crate"
done

# Explicit verification of critical local PASE changes.
SIGNAL="$TMP/crate-patches/signal-hook-0.3.18/src"
RUSTIX="$TMP/crate-patches/rustix-1.1.4/src/backend/libc/termios/syscalls.rs"

for file in \
    "$SIGNAL/iterator/backend.rs" \
    "$SIGNAL/low_level/pipe.rs"
do
    grep -Fq \
        '#[cfg(any(target_os = "aix", target_env = "pase"))]' \
        "$file" ||
        die "Missing PASE signal-hook condition: $file"

    grep -Fq \
        '#[cfg(not(any(target_os = "aix", target_env = "pase")))]' \
        "$file" ||
        die "Missing complementary signal-hook condition: $file"
done

grep -Fq 'native.c_cc[c::VMIN as usize] = 1;' "$RUSTIX" ||
    die "Missing rustix VMIN correction."

grep -Fq 'native.c_cc[c::VTIME as usize] = 0;' "$RUSTIX" ||
    die "Missing rustix VTIME correction."

# Record preparation metadata.
printf '%s\n' "$SHA" > crate-patches/.prepared-sha256

cp "$TMP/expected-inputs" \
    crate-patches/.prepared-inputs

generate_manifest "$TMP/crate-patches" \
    > "$TMP/files.sha256"

[ -s "$TMP/files.sha256" ] ||
    die "Generated manifest is empty."

cp "$TMP/files.sha256" \
    crate-patches/.prepared-files.sha256

# Stage on the destination filesystem before publication.
STAGE=$(mktemp -d "$COMPAT/.publish.XXXXXX")

cp -Rp "$TMP/crate-patches/." "$STAGE/"

generate_manifest "$STAGE" > "$TMP/staged-files.sha256"

cmp "$TMP/files.sha256" "$TMP/staged-files.sha256" ||
    die "Staging integrity verification failed."

[ ! -e "$DEST" ] && [ ! -L "$DEST" ] ||
    die "Destination appeared during preparation."

mv "$STAGE" "$DEST"
STAGE=""

echo
echo "Prepared successfully."
echo "All six patches verified."
echo "Crate integrity manifest created."
